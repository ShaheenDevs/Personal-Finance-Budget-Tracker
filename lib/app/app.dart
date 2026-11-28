import 'package:personal_finance_budget_tracker/repositories/local_finance_repository.dart';
import 'package:personal_finance_budget_tracker/services/app_security_service.dart';
import 'package:personal_finance_budget_tracker/services/premium_entitlement_service.dart';
import 'package:personal_finance_budget_tracker/ui/views/premium/premium_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/settings/settings_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/accounts/accounts_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/dashboard/dashboard_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/categories_tags/categories_tags_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/budgets/budgets_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/transactions/transactions_view.dart';
import 'package:personal_finance_budget_tracker/ui/views/reports/reports_view.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';

@StackedApp(
  routes: [
    MaterialRoute(page: DashboardView, initial: true),
    MaterialRoute(page: AccountsView),
    MaterialRoute(page: TransactionsView),
    MaterialRoute(page: CategoriesTagsView),
    MaterialRoute(page: BudgetsView),
    MaterialRoute(page: ReportsView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: PremiumView),
  ],
  dependencies: [
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: LocalFinanceRepository),
    LazySingleton(classType: AppSecurityService),
    LazySingleton(classType: PremiumEntitlementService),
  ],
)
class App {}
