import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/transactions_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/currency_text.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetsAsync = ref.watch(assetsStreamProvider);
    final txnsAsync = ref.watch(transactionsStreamProvider);
    final authAsync = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('DollarDirector')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Auth status card
          AppCard(
            child: authAsync.when(
              data: (user) => user != null
                  ? Text(
                      'Signed in as ${user['email']}',
                      style: const TextStyle(color: AppColors.primary, fontSize: 14),
                    )
                  : Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Not signed in',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/settings'),
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
              loading: () => const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 16),

          // Summary row
          assetsAsync.when(
            data: (assets) => txnsAsync.when(
              data: (txns) {
                final total = assets.fold(0.0, (sum, a) => sum + a.balance);
                final inflow = txns
                    .where((t) => t.type == 'add')
                    .fold(0.0, (sum, t) => sum + t.amount);
                final outflow = txns
                    .where((t) => t.type == 'subtract')
                    .fold(0.0, (sum, t) => sum + t.amount);
                final recent = txns
                    .where((t) => DateTime.now().difference(t.date).inDays <= 7)
                    .length;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _SummaryCard(label: 'Total Balance', amount: total)),
                        const SizedBox(width: 8),
                        Expanded(child: _SummaryCard(label: 'Total Inflow', amount: inflow, color: AppColors.success)),
                        const SizedBox(width: 8),
                        Expanded(child: _SummaryCard(label: 'Total Outflow', amount: outflow, color: AppColors.danger)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppCard(
                      child: Row(
                        children: [
                          const Text('Recent Activity (7d)', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          const Spacer(),
                          Text('$recent transactions', style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),

          const SizedBox(height: 24),
          const Text('Quick Access', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          // Nav cards grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.2,
            children: [
              _NavCard(icon: Icons.account_balance_wallet, label: 'Assets', onTap: () => context.go('/assets')),
              _NavCard(icon: Icons.swap_horiz, label: 'Transactions', onTap: () => context.go('/transactions')),
              _NavCard(icon: Icons.bar_chart, label: 'Reports', onTap: () => context.go('/reports')),
              _NavCard(icon: Icons.settings, label: 'Settings', onTap: () => context.go('/settings')),
            ],
          ),

          // First-launch hint
          assetsAsync.when(
            data: (assets) => assets.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text(
                        'Add your first asset to get started.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color? color;

  const _SummaryCard({required this.label, required this.amount, this.color});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          CurrencyText(amount, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
