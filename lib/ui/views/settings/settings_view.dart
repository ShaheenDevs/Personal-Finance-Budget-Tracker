// ignore_for_file: require_trailing_commas

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:personal_finance_budget_tracker/app/app.locator.dart';
import 'package:personal_finance_budget_tracker/app/app.router.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:personal_finance_budget_tracker/services/app_security_service.dart';
import 'package:personal_finance_budget_tracker/ui/views/settings/settings_viewmodel.dart';
import 'package:personal_finance_budget_tracker/ui/widgets/app_bottom_sheet.dart';
import 'package:stacked/stacked.dart';

class SettingsView extends StackedView<SettingsViewModel> {
  const SettingsView({super.key, this.securityService});

  final AppSecurityService? securityService;

  @override
  SettingsViewModel viewModelBuilder(BuildContext context) =>
      SettingsViewModel(securityService: securityService);

  @override
  void onViewModelReady(SettingsViewModel viewModel) => viewModel.initialise();

  Future<String?> _requestPin(BuildContext context, {required bool confirm}) {
    final controller = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => AppBottomSheet(
        title: Text(confirm ? 'Confirm current PIN' : 'Set a 6-digit PIN'),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            labelText: '6-digit PIN',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(sheetContext, controller.text),
            child: Text(confirm ? 'Turn off' : 'Enable lock'),
          ),
        ],
      ),
    );
  }

  @override
  Widget builder(
    BuildContext context,
    SettingsViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Security', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: viewModel.lockEnabled,
              onChanged: viewModel.isBusy
                  ? null
                  : (enabled) async {
                      if (enabled) {
                        final pin = await _requestPin(context, confirm: false);
                        if (pin != null) await viewModel.enableWithPin(pin);
                      } else {
                        final pin = await _requestPin(context, confirm: true);
                        if (pin != null) await viewModel.disableWithPin(pin);
                      }
                    },
              title: const Text('App lock'),
              subtitle: Text(
                viewModel.lockEnabled
                    ? 'Require your PIN when you return to the app.'
                    : 'Protect this app with a secure 6-digit PIN.',
              ),
              secondary: const Icon(Icons.lock_outline),
            ),
          ),
          if (viewModel.isBusy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (viewModel.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              viewModel.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          if (viewModel.successMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              viewModel.successMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: const Text('Premium subscription'),
              subtitle: const Text('Monthly/yearly plans, status and restore'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  locator<NavigationService>().navigateTo(Routes.premiumView),
            ),
          ),
          const SizedBox(height: 20),
          Text('Preferences', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Default currency'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: viewModel.defaultCurrency,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      helperText:
                          'Used as the starting currency for new accounts.',
                    ),
                    items: [
                      for (final currency
                          in SettingsViewModel.supportedCurrencies)
                        DropdownMenuItem(
                          value: currency,
                          child: Text(currency),
                        ),
                    ],
                    onChanged: viewModel.isBusy
                        ? null
                        : (value) {
                            if (value != null)
                              viewModel.saveDefaultCurrency(value);
                          },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your PIN is protected using Android secure storage and a salted PBKDF2-SHA256 hash. It is not stored as plain text.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
