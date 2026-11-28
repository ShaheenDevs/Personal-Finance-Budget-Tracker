import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../models/premium_models.dart';
import 'premium_billing_gateway.dart';

class GooglePlayBillingGateway implements PremiumBillingGateway {
  GooglePlayBillingGateway({InAppPurchase? inAppPurchase})
      : _inAppPurchase = inAppPurchase ?? InAppPurchase.instance;

  final InAppPurchase _inAppPurchase;

  @override
  Stream<List<PremiumPurchaseUpdate>> get purchaseUpdates =>
      _inAppPurchase.purchaseStream.map(
        (purchases) => purchases.map(_mapPurchase).toList(),
      );

  @override
  Future<bool> isAvailable() => _inAppPurchase.isAvailable();

  @override
  Future<List<PremiumStoreProduct>> loadProducts() async {
    final response = await _inAppPurchase.queryProductDetails(
      PremiumPlan.productIds,
    );
    if (response.error != null) {
      throw StateError(response.error!.message);
    }
    return response.productDetails.map((details) {
      String? offerToken;
      if (details is GooglePlayProductDetails) {
        final index = details.subscriptionIndex;
        final offers = details.productDetails.subscriptionOfferDetails;
        if (index != null && offers != null && index < offers.length) {
          offerToken = offers[index].offerIdToken;
        }
      }
      return PremiumStoreProduct(details: details, offerToken: offerToken);
    }).toList();
  }

  @override
  Future<void> buy(PremiumStoreProduct product) async {
    final token = product.offerToken;
    if (token == null || token.isEmpty) {
      throw StateError('Google Play did not return a valid subscription offer.');
    }
    final accepted = await _inAppPurchase.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
        productDetails: product.details,
        offerToken: token,
      ),
    );
    if (!accepted) {
      throw StateError('Google Play could not start the purchase flow.');
    }
  }

  @override
  Future<List<PremiumPurchaseUpdate>> restorePurchases() async {
    final android = _inAppPurchase
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final response = await android.queryPastPurchases();
    if (response.error != null) {
      throw StateError(response.error!.message);
    }
    return response.pastPurchases
        .where((purchase) => PremiumPlan.productIds.contains(purchase.productID))
        .map(_mapPurchase)
        .toList();
  }

  PremiumPurchaseUpdate _mapPurchase(PurchaseDetails purchase) {
    final state = switch (purchase.status) {
      PurchaseStatus.pending => PremiumPurchaseState.pending,
      PurchaseStatus.purchased => PremiumPurchaseState.purchased,
      PurchaseStatus.restored => PremiumPurchaseState.restored,
      PurchaseStatus.error => PremiumPurchaseState.error,
      PurchaseStatus.canceled => PremiumPurchaseState.canceled,
    };
    return PremiumPurchaseUpdate(
      productId: purchase.productID,
      state: state,
      pendingCompletePurchase: purchase.pendingCompletePurchase,
      transactionDate: purchase.transactionDate,
      errorMessage: purchase.error?.message,
      complete: () => _completeIfRequired(purchase),
    );
  }

  Future<void> _completeIfRequired(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      await _inAppPurchase.completePurchase(purchase);
    }
  }
}
