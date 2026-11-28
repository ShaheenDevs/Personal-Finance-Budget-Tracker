import '../models/premium_models.dart';

abstract interface class PremiumBillingGateway {
  Stream<List<PremiumPurchaseUpdate>> get purchaseUpdates;
  Future<bool> isAvailable();
  Future<List<PremiumStoreProduct>> loadProducts();
  Future<void> buy(PremiumStoreProduct product);
  Future<List<PremiumPurchaseUpdate>> restorePurchases();
}
