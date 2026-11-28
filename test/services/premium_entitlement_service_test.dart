import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_budget_tracker/models/premium_models.dart';
import 'package:personal_finance_budget_tracker/services/premium_billing_gateway.dart';
import 'package:personal_finance_budget_tracker/services/premium_entitlement_service.dart';

class MemoryEntitlementStore implements PremiumEntitlementStore {
  final Map<String, String> values = {};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

class FakeBillingGateway implements PremiumBillingGateway {
  final StreamController<List<PremiumPurchaseUpdate>> controller =
      StreamController<List<PremiumPurchaseUpdate>>.broadcast();
  bool available = true;
  List<PremiumPurchaseUpdate> owned = [];
  List<PremiumStoreProduct> products = [];
  bool buyCalled = false;

  @override
  Stream<List<PremiumPurchaseUpdate>> get purchaseUpdates => controller.stream;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<List<PremiumStoreProduct>> loadProducts() async => products;
  @override
  Future<void> buy(PremiumStoreProduct product) async {
    buyCalled = true;
  }
  @override
  Future<List<PremiumPurchaseUpdate>> restorePurchases() async => owned;
  Future<void> close() => controller.close();
}

void main() {
  late FakeBillingGateway billing;
  late MemoryEntitlementStore store;
  late PremiumEntitlementService service;

  setUp(() {
    billing = FakeBillingGateway();
    store = MemoryEntitlementStore();
    service = PremiumEntitlementService(
      billing: billing,
      store: store,
      clock: () => DateTime(2026, 11, 28),
    );
  });

  tearDown(() async {
    service.dispose();
    await billing.close();
  });

  PremiumPurchaseUpdate purchase({
    PremiumPurchaseState state = PremiumPurchaseState.purchased,
    bool needsCompletion = false,
    Future<void> Function()? complete,
  }) =>
      PremiumPurchaseUpdate(
        productId: PremiumPlan.monthly.productId,
        state: state,
        pendingCompletePurchase: needsCompletion,
        complete: complete,
      );

  test('does not unlock Premium while a payment is pending', () async {
    await service.initialise();
    await service.processPurchaseUpdates([
      purchase(state: PremiumPurchaseState.pending),
    ]);
    expect(service.isPremium, isFalse);
    expect(service.statusMessage, contains('pending'));
  });

  test('unlocks Premium only after a completed Play purchase update', () async {
    await service.initialise();
    var completed = false;
    await service.processPurchaseUpdates([
      purchase(
        needsCompletion: true,
        complete: () async => completed = true,
      ),
    ]);
    expect(service.isPremium, isTrue);
    expect(service.activePlan, PremiumPlan.monthly);
    expect(completed, isTrue);
    expect(store.values['premium_entitlement_active'], 'true');
  });

  test('restore clears a cached entitlement when Play reports no ownership',
      () async {
    store.values['premium_entitlement_active'] = 'true';
    store.values['premium_entitlement_product'] = PremiumPlan.yearly.productId;
    await service.initialise();
    expect(service.isPremium, isFalse);
    expect(store.values['premium_entitlement_active'], 'false');
  });

  test('keeps cached entitlement when Google Play is unavailable', () async {
    store.values['premium_entitlement_active'] = 'true';
    store.values['premium_entitlement_product'] = PremiumPlan.monthly.productId;
    billing.available = false;
    await service.initialise();
    expect(service.isPremium, isTrue);
    expect(service.statusMessage, contains('unavailable'));
  });

  test('central feature policy only unlocks premium features with entitlement',
      () async {
    await service.initialise();
    expect(service.canUse(PremiumFeature.basicFinance), isTrue);
    expect(service.canUse(PremiumFeature.advancedAnalytics), isFalse);
    await service.processPurchaseUpdates([purchase()]);
    expect(service.canUse(PremiumFeature.advancedAnalytics), isTrue);
    expect(service.canUse(PremiumFeature.unlimitedAccounts), isTrue);
  });

  test('failed and canceled purchases do not grant Premium', () async {
    await service.initialise();
    await service.processPurchaseUpdates([
      purchase(state: PremiumPurchaseState.error),
    ]);
    expect(service.isPremium, isFalse);
    await service.processPurchaseUpdates([
      purchase(state: PremiumPurchaseState.canceled),
    ]);
    expect(service.isPremium, isFalse);
  });
}
