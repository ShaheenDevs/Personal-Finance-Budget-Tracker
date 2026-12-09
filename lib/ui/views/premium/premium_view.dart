// ignore_for_file: require_trailing_commas

import 'package:flutter/material.dart';
import 'package:personal_finance_budget_tracker/models/premium_models.dart';
import 'package:personal_finance_budget_tracker/ui/views/premium/premium_viewmodel.dart';
import 'package:personal_finance_budget_tracker/ui/widgets/app_animated_icon.dart';
import 'package:stacked/stacked.dart';

class PremiumView extends StackedView<PremiumViewModel> {
  const PremiumView({super.key});

  @override
  PremiumViewModel viewModelBuilder(BuildContext context) => PremiumViewModel();

  @override
  void onViewModelReady(PremiumViewModel viewModel) => viewModel.initialise();

  @override
  Widget builder(
    BuildContext context,
    PremiumViewModel viewModel,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppAnimatedIcon(kind: AppIconKind.report, size: 42),
                  const SizedBox(height: 12),
                  Text(
                    viewModel.isPremium
                        ? 'Premium is active'
                        : 'Unlock Premium',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    viewModel.statusMessage ??
                        'Choose a subscription plan from Google Play.',
                  ),
                  if (viewModel.activePlan != null) ...[
                    const SizedBox(height: 8),
                    Text('Plan: ${viewModel.activePlan!.label}'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Planned Premium features', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const _FeatureTile(
            icon: Icons.insights_outlined,
            title: 'Advanced analytics',
            subtitle: 'Planned: deeper trends and financial insights.',
          ),
          const _FeatureTile(
            icon: Icons.account_balance_outlined,
            title: 'Unlimited accounts',
            subtitle:
                'Planned: no premium account cap. No free-tier cap is enforced yet.',
          ),
          const _FeatureTile(
            icon: Icons.autorenew,
            title: 'Recurring automation',
            subtitle: 'Planned: automated recurring transaction workflows.',
          ),
          const _FeatureTile(
            icon: Icons.assessment_outlined,
            title: 'Advanced reports',
            subtitle: 'Planned: more detailed reports and breakdowns.',
          ),
          const SizedBox(height: 20),
          Text('Subscription plans', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (viewModel.isBusy && viewModel.products.isEmpty)
            const Center(child: CircularProgressIndicator())
          else if (viewModel.products.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Monthly and yearly plans appear when matching products are created and activated in Google Play Console.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            for (final plan in PremiumPlan.values)
              for (final product in viewModel.products.where(
                (item) => item.id == plan.productId,
              ))
                Card(
                  child: ListTile(
                    title: Text(plan.label),
                    subtitle: Text(
                      product.description.isEmpty
                          ? product.title
                          : product.description,
                    ),
                    trailing: FilledButton(
                      onPressed: viewModel.isBusy
                          ? null
                          : () => viewModel.purchase(product),
                      child: Text(product.price),
                    ),
                  ),
                ),
          if (viewModel.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              viewModel.errorMessage!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: viewModel.isBusy ? null : viewModel.restorePurchases,
            icon: const Icon(Icons.restore),
            label: const Text('Restore purchases'),
          ),
          TextButton.icon(
            onPressed: viewModel.isBusy ? null : viewModel.loadProducts,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh plans'),
          ),
          const SizedBox(height: 20),
          const _ClientOnlyNotice(),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
  );
}

class _ClientOnlyNotice extends StatelessWidget {
  const _ClientOnlyNotice();

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'Client-only billing notice: this app checks purchase ownership through Google Play on this device and stores a local entitlement cache. There is no server-side receipt verification, so a modified app or altered local data may bypass Premium access. Subscription expiry or renewal may not be reflected until Google Play can be queried. Core financial records are never locked by Premium status.',
        style: TextStyle(fontSize: 12, height: 1.45),
      ),
    ),
  );
}
