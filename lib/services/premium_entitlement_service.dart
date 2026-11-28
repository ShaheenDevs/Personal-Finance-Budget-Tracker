import 'dart:async';
import 'package:flutter/foundation.dart';

import '../app/app.locator.dart';
import '../models/premium_models.dart';
import '../repositories/local_finance_repository.dart';
import 'google_play_billing_gateway.dart';
import 'premium_billing_gateway.dart';

abstract interface class PremiumEntitlementStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class DriftPremiumEntitlementStore implements PremiumEntitlementStore {
  DriftPremiumEntitlementStore(this._repository);
  final LocalFinanceRepository _repository;

  @override
  Future<String?> read(String key) => _repository.getPreference(key);

  @override
  Future<void> write(String key, String value) =>
      _repository.setPreference(key, value);
}

class PremiumEntitlementService extends ChangeNotifier {
  PremiumEntitlementService({
    PremiumBillingGateway? billing,
    PremiumEntitlementStore? store,
    DateTime Function()? clock,
  })  : _billing = billing ?? GooglePlayBillingGateway(),
        _store = store ??
            DriftPremiumEntitlementStore(locator<LocalFinanceRepository>()),
        _clock = clock ?? DateTime.now {
    _purchaseSubscription = _billing.purchaseUpdates.listen(
      (updates) => unawaited(processPurchaseUpdates(updates)),
      onError: (Object error) {
        statusMessage = 'Google Play purchase updates could not be received.';
        notifyListeners();
      },
    );
  }

  static const _activeKey = 'premium_entitlement_active';
  static const _productKey = 'premium_entitlement_product';
  static const _checkedAtKey = 'premium_entitlement_checked_at';

  final PremiumBillingGateway _billing;
  final PremiumEntitlementStore _store;
  final DateTime Function() _clock;
  StreamSubscription<List<PremiumPurchaseUpdate>>? _purchaseSubscription;

  bool _initialised = false;
  bool isPremium = false;
  bool isStoreAvailable = false;
  bool isRefreshing = false;
  String? activeProductId;
  DateTime? lastCheckedAt;
  String? statusMessage;

  PremiumPlan? get activePlan => activeProductId == null
      ? null
      : PremiumPlan.fromProductId(activeProductId!);

  bool canUse(PremiumFeature feature) =>
      !feature.requiresPremium || isPremium;

  Future<void> initialise() async {
    if (_initialised) return;
    _initialised = true;
    try {
      isPremium = await _store.read(_activeKey) == 'true';
      activeProductId = await _store.read(_productKey);
      final checkedAt = await _store.read(_checkedAtKey);
      lastCheckedAt = checkedAt == null ? null : DateTime.tryParse(checkedAt);
      statusMessage = isPremium
          ? 'Premium access is cached on this device; checking Google Play.'
          : 'Checking Google Play subscription status.';
      notifyListeners();
    } catch (_) {
      isPremium = false;
      statusMessage = 'Saved subscription status could not be read.';
      notifyListeners();
    }
    await refreshEntitlement();
  }

  Future<List<PremiumStoreProduct>> loadProducts() async {
    if (!await _billing.isAvailable()) {
      isStoreAvailable = false;
      statusMessage = 'Google Play Billing is not available on this device.';
      notifyListeners();
      return [];
    }
    isStoreAvailable = true;
    final products = await _billing.loadProducts();
    if (products.isEmpty) {
      statusMessage =
          'Subscription products are not available. Check Play Console product IDs and activation.';
    }
    notifyListeners();
    return products;
  }

  Future<void> purchase(PremiumStoreProduct product) async {
    if (!PremiumPlan.productIds.contains(product.id)) {
      throw ArgumentError.value(product.id, 'product', 'Unknown premium plan.');
    }
    if (!isStoreAvailable && !await _billing.isAvailable()) {
      throw StateError('Google Play Billing is not available.');
    }
    await _billing.buy(product);
    statusMessage =
        'Google Play purchase screen opened. Premium activates only after a completed purchase update.';
    notifyListeners();
  }

  Future<void> restorePurchases() => refreshEntitlement();

  Future<void> refreshEntitlement() async {
    if (isRefreshing) return;
    isRefreshing = true;
    notifyListeners();
    try {
      isStoreAvailable = await _billing.isAvailable();
      if (!isStoreAvailable) {
        statusMessage =
            'Google Play is unavailable. The saved status may be out of date.';
        return;
      }
      final owned = await _billing.restorePurchases();
      final validOwned = owned.where((purchase) =>
          PremiumPlan.productIds.contains(purchase.productId) &&
          (purchase.state == PremiumPurchaseState.purchased ||
              purchase.state == PremiumPurchaseState.restored));
      final active = validOwned.isNotEmpty;
      isPremium = active;
      activeProductId = active ? validOwned.first.productId : null;
      lastCheckedAt = _clock();
      statusMessage = active
          ? 'Google Play reports an active Premium purchase on this device.'
          : 'No active Premium subscription was found in Google Play.';
      await _persist();
      for (final purchase in validOwned) {
        await _complete(purchase);
      }
    } catch (_) {
      statusMessage =
          'Could not refresh Google Play status. The last saved status is retained.';
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> processPurchaseUpdates(
    List<PremiumPurchaseUpdate> updates,
  ) async {
    for (final purchase in updates) {
      if (!PremiumPlan.productIds.contains(purchase.productId)) continue;
      switch (purchase.state) {
        case PremiumPurchaseState.pending:
          statusMessage =
              'Payment is pending. Premium unlocks after Google Play confirms payment.';
          break;
        case PremiumPurchaseState.purchased:
        case PremiumPurchaseState.restored:
          isPremium = true;
          activeProductId = purchase.productId;
          lastCheckedAt = _clock();
          statusMessage =
              'Google Play reported a completed Premium purchase on this device.';
          await _persist();
          await _complete(purchase);
          break;
        case PremiumPurchaseState.error:
          statusMessage =
              purchase.errorMessage ?? 'Google Play could not complete payment.';
          break;
        case PremiumPurchaseState.canceled:
          statusMessage = 'Purchase was canceled. No payment was confirmed.';
          break;
      }
    }
    notifyListeners();
  }

  Future<void> _complete(PremiumPurchaseUpdate purchase) async {
    if (purchase.pendingCompletePurchase && purchase.complete != null) {
      try {
        await purchase.complete!();
      } catch (_) {
        statusMessage =
            'Purchase received, but Google Play acknowledgement needs another attempt.';
      }
    }
  }

  Future<void> _persist() async {
    await _store.write(_activeKey, isPremium.toString());
    await _store.write(_productKey, activeProductId ?? '');
    await _store.write(
      _checkedAtKey,
      lastCheckedAt?.toIso8601String() ?? '',
    );
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }
}
