import 'package:in_app_purchase/in_app_purchase.dart';

enum PremiumPlan {
  monthly('personal_finance_premium_monthly', 'Monthly'),
  yearly('personal_finance_premium_yearly', 'Yearly');

  const PremiumPlan(this.productId, this.label);
  final String productId;
  final String label;

  static Set<String> get productIds =>
      PremiumPlan.values.map((plan) => plan.productId).toSet();

  static PremiumPlan? fromProductId(String productId) {
    for (final plan in PremiumPlan.values) {
      if (plan.productId == productId) return plan;
    }
    return null;
  }
}

enum PremiumFeature {
  advancedAnalytics,
  unlimitedAccounts,
  recurringAutomation,
  advancedReports,
  basicFinance;

  bool get requiresPremium => this != PremiumFeature.basicFinance;
}

enum PremiumPurchaseState { pending, purchased, restored, error, canceled }

class PremiumStoreProduct {
  const PremiumStoreProduct({required this.details, required this.offerToken});
  final ProductDetails details;
  final String? offerToken;
  String get id => details.id;
  String get price => details.price;
  String get title => details.title;
  String get description => details.description;
}

class PremiumPurchaseUpdate {
  const PremiumPurchaseUpdate({
    required this.productId,
    required this.state,
    required this.pendingCompletePurchase,
    this.transactionDate,
    this.errorMessage,
    this.complete,
  });
  final String productId;
  final PremiumPurchaseState state;
  final bool pendingCompletePurchase;
  final String? transactionDate;
  final String? errorMessage;
  final Future<void> Function()? complete;
}
