import 'package:stacked/stacked.dart';

import '../../../app/app.locator.dart';
import '../../../models/premium_models.dart';
import '../../../services/premium_entitlement_service.dart';

class PremiumViewModel extends BaseViewModel {
  PremiumViewModel({PremiumEntitlementService? service})
      : _service = service ?? locator<PremiumEntitlementService>();

  final PremiumEntitlementService _service;
  List<PremiumStoreProduct> products = [];
  String? errorMessage;

  bool get isPremium => _service.isPremium;
  String? get statusMessage => _service.statusMessage;
  PremiumPlan? get activePlan => _service.activePlan;

  void initialise() {
    _service.addListener(_onEntitlementChanged);
    loadProducts();
  }

  Future<void> loadProducts() async {
    setBusy(true);
    errorMessage = null;
    try {
      products = await _service.loadProducts();
    } catch (_) {
      errorMessage = 'Could not load subscription plans. Please try again.';
    } finally {
      setBusy(false);
    }
  }

  Future<void> purchase(PremiumStoreProduct product) async {
    setBusy(true);
    errorMessage = null;
    try {
      await _service.purchase(product);
    } catch (_) {
      errorMessage = 'Could not start the purchase. Please try again.';
    } finally {
      setBusy(false);
    }
  }

  Future<void> restorePurchases() async {
    setBusy(true);
    errorMessage = null;
    await _service.restorePurchases();
    setBusy(false);
  }

  void _onEntitlementChanged() => notifyListeners();

  @override
  void dispose() {
    _service.removeListener(_onEntitlementChanged);
    super.dispose();
  }
}
