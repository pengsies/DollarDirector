import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/database/app_database.dart';
import '../../core/models/transaction.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/transactions_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/currency_text.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/relative_time.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  bool _filtersOpen = false;
  String? _filterAssetId;
  String _filterType = 'all';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionsStreamProvider);
    final assetsAsync = ref.watch(assetsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'recurring') context.push('/recurring');
              if (v == 'add_recurring') context.push('/recurring/add');
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'recurring', child: Text('View Recurring')),
              PopupMenuItem(value: 'add_recurring', child: Text('Add Recurring')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter toggle bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: GestureDetector(
              onTap: () => setState(() => _filtersOpen = !_filtersOpen),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.filter_list, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    const Text('Filters', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const Spacer(),
                    Icon(_filtersOpen ? Icons.expand_less : Icons.expand_more,
                        size: 18, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          if (_filtersOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  assetsAsync.when(
                    data: (assets) => DropdownButtonFormField<String?>(
                      value: _filterAssetId,
                      decoration: const InputDecoration(labelText: 'Asset'),
                      dropdownColor: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All assets')),
                        ...assets.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
                      ],
                      onChanged: (v) => setState(() => _filterAssetId = v),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _filterType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    dropdownColor: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All')),
                      DropdownMenuItem(value: 'add', child: Text('Add')),
                      DropdownMenuItem(value: 'subtract', child: Text('Subtract')),
                      DropdownMenuItem(value: 'accountCreated', child: Text('Account Created')),
                    ],
                    onChanged: (v) => setState(() => _filterType = v!),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Search description',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                    style: const TextStyle(fontSize: 16),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: txnsAsync.when(
              data: (txns) {
                final assetsMap = {
                  for (final a in assetsAsync.valueOrNull ?? <AssetsTableData>[]) a.id: a.type
                };
                final filtered = txns.where((t) {
                  if (_filterAssetId != null && t.assetId != _filterAssetId) return false;
                  if (_filterType != 'all' && t.type != _filterType) return false;
                  if (_search.isNotEmpty &&
                      !t.description.toLowerCase().contains(_search.toLowerCase())) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) return const EmptyState('No transactions match your filters.');
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _TxnTile(
                    txn: filtered[i],
                    assetType: assetsMap[filtered[i].assetId],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTxnSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTxnSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => _AddTransactionSheet(ref: ref),
    );
  }
}

class _TxnTile extends StatelessWidget {
  final TransactionsTableData txn;
  final String? assetType;
  const _TxnTile({required this.txn, this.assetType});

  String _assetTypeLabel(String type) {
    return switch (type) {
      'cash' => 'Cash',
      'investments' => 'Investments',
      'savings' => 'Savings',
      'cards' => 'Cards',
      'loyalty' => 'Loyalty',
      'custom' => 'Custom',
      _ => type[0].toUpperCase() + type.substring(1),
    };
  }

  @override
  Widget build(BuildContext context) {
    final type = TransactionType.values.byName(txn.type);
    Color chipColor;
    String typeLabel;
    switch (type) {
      case TransactionType.add:
        chipColor = AppColors.success;
        typeLabel = 'Add';
      case TransactionType.subtract:
        chipColor = AppColors.danger;
        typeLabel = 'Subtract';
      case TransactionType.accountCreated:
        chipColor = AppColors.info;
        typeLabel = 'Created';
    }

    final signedAmount = type == TransactionType.subtract ? -txn.amount : txn.amount;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: chipColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: chipColor.withValues(alpha: 0.4)),
            ),
            child: Text(typeLabel, style: TextStyle(fontSize: 11, color: chipColor)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(txn.assetName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    if (assetType != null) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(_assetTypeLabel(assetType!), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ),
                    ],
                  ],
                ),
                Text(txn.description, style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CurrencyText(signedAmount, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), showSign: true, colored: true),
              RelativeTime(txn.date),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddTransactionSheet extends StatefulWidget {
  final WidgetRef ref;
  const _AddTransactionSheet({required this.ref});

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TransactionType _type = TransactionType.add;
  String? _selectedAssetId;
  String? _selectedAssetName;
  bool _loading = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAssetId == null) return;
    setState(() => _loading = true);
    try {
      await widget.ref.read(assetsNotifierProvider.notifier).addTransaction(
            assetId: _selectedAssetId!,
            assetName: _selectedAssetName!,
            type: _type,
            amount: double.parse(_amountCtrl.text.trim()),
            description: _descCtrl.text.trim(),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetsAsync = widget.ref.watch(assetsStreamProvider);
    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Transaction', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            assetsAsync.when(
              data: (assets) => DropdownButtonFormField<String>(
                value: _selectedAssetId,
                decoration: const InputDecoration(labelText: 'Asset'),
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                items: assets.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedAssetId = v;
                    _selectedAssetName = assets.firstWhere((a) => a.id == v).name;
                  });
                },
                validator: (v) => v == null ? 'Select an asset' : null,
              ),
              loading: () => const CircularProgressIndicator(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TransactionType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              dropdownColor: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              items: const [
                DropdownMenuItem(value: TransactionType.add, child: Text('Add')),
                DropdownMenuItem(value: TransactionType.subtract, child: Text('Subtract')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 16),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (double.tryParse(v.trim()) == null) return 'Invalid number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
              style: const TextStyle(fontSize: 16),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('Add Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}
