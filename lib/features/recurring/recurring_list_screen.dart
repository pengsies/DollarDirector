import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/recurring_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/empty_state.dart';

class RecurringListScreen extends ConsumerWidget {
  const RecurringListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringStreamProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: recurringAsync.when(
        data: (items) => items.isEmpty
            ? const EmptyState('No recurring transactions. Tap + to add one.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final item = items[i];
                  final freq = item.frequency[0].toUpperCase() + item.frequency.substring(1);
                  return AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                '$freq · ${item.type == 'add' ? '+' : '-'}${item.amount.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                              Text(
                                item.isActive ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: item.isActive ? AppColors.success : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: item.isActive,
                          onChanged: (v) => ref
                              .read(recurringNotifierProvider.notifier)
                              .setActive(item.id, v),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: AppColors.textSecondary),
                          onPressed: () => context.push('/recurring/edit/${item.id}'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 18, color: AppColors.danger),
                          onPressed: () => _confirmDelete(context, ref, item.id, item.name),
                        ),
                      ],
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/recurring/add'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete recurring transaction'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(recurringNotifierProvider.notifier).delete(id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
