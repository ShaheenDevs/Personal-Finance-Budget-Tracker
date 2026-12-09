import 'package:flutter/material.dart';
import 'package:personal_finance_budget_tracker/app/app.locator.dart';
import 'package:personal_finance_budget_tracker/app/app.router.dart';
import 'package:personal_finance_budget_tracker/app/app_theme.dart';
import 'package:personal_finance_budget_tracker/services/app_security_service.dart';
import 'package:personal_finance_budget_tracker/services/premium_entitlement_service.dart';
import 'package:personal_finance_budget_tracker/ui/views/app_lock/app_lock_gate.dart';
import 'package:personal_finance_budget_tracker/ui/widgets/app_backdrop.dart';
import 'package:stacked_services/stacked_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await locator<PremiumEntitlementService>().initialise();
  runApp(const PersonalFinanceApp());
}

class PersonalFinanceApp extends StatelessWidget {
  const PersonalFinanceApp({super.key, this.securityService});
  final AppSecurityService? securityService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Personal Finance',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    initialRoute: Routes.dashboardView,
    onGenerateRoute: StackedRouter().onGenerateRoute,
    navigatorKey: StackedService.navigatorKey,
    navigatorObservers: [StackedService.routeObserver],
    builder: (context, child) => AppBackdrop(
      child: AppLockGate(
        securityService: securityService,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}
