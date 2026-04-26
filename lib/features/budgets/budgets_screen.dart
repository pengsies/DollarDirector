import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/budget.dart';
import '../../core/providers/budgets_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/empty_state.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: budgetsAsync.when(
        data: (budgets) => budgets.isEmpty
            ? const EmptyState('No budgets yet. Tap + to create one.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: budgets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _BudgetCard(budget: budgets[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/budgets/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  final dynamic budget;

  const _BudgetCard({required this.budget});

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete budget'),
        content: Text('Delete "${budget.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(budgetsNotifierProvider.notifier).delete(budget.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spendingAsync = ref.watch(budgetSpendingProvider(budget.id));
    final currency = ref.watch(currencyNotifierProvider).valueOrNull ?? 'USD';
    final symbol = _currencySymbol(currency);
    final period = BudgetPeriod.values.byName(budget.period);
    final periodLabel = budgetPeriodLabel(period);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      '${budget.assetName} · $periodLabel',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                onPressed: () => context.push('/budgets/edit/${budget.id}'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete, size: 18, color: AppColors.danger),
                onPressed: () => _confirmDelete(context, ref),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          spendingAsync.when(
            data: (spending) {
              final ratio = budget.limitAmount > 0 ? (spending / budget.limitAmount).clamp(0.0, 1.0) : 0.0;
              final overBudget = spending > budget.limitAmount;
              final nearLimit = !overBudget && ratio >= 0.8;
              final barColor = overBudget
                  ? AppColors.danger
                  : nearLimit
                      ? Colors.orange
                      : AppColors.success;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '$symbol${spending.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 13, color: barColor, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        ' / $symbol${budget.limitAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const Spacer(),
                      if (overBudget)
                        const Text('Over budget',
                            style: TextStyle(fontSize: 11, color: AppColors.danger)),
                    ],
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 6,
              child: LinearProgressIndicator(),
            ),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _currencySymbol(String currency) {
    switch (currency) {
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'SGD':
        return 'S\$';
      default:
        return '\$';
    }
  }
}
