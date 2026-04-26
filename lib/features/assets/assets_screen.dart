import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/models/asset.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/currency_text.dart';
import '../../shared/widgets/empty_state.dart';

class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetsAsync = ref.watch(assetsStreamProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Assets')),
      body: assetsAsync.when(
        data: (assets) => assets.isEmpty
            ? const EmptyState('No assets yet. Tap + to add one.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: assets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final asset = assets[i];
                  return AppCard(
                    onTap: () => context.push('/assets/${asset.id}'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(asset.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                asset.type[0].toUpperCase() + asset.type.substring(1),
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        CurrencyText(
                          asset.balance,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          colored: true,
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
                      ],
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAssetSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddAssetSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => AddAssetSheet(ref: ref),
    );
  }
}

class AddAssetSheet extends StatefulWidget {
  final WidgetRef ref;
  const AddAssetSheet({super.key, required this.ref});

  @override
  State<AddAssetSheet> createState() => _AddAssetSheetState();
}

class _AddAssetSheetState extends State<AddAssetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tickerCtrl = TextEditingController();
  AssetType _type = AssetType.cash;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    _descCtrl.dispose();
    _tickerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.ref.read(assetsNotifierProvider.notifier).createAsset(
            name: _nameCtrl.text.trim(),
            type: _type,
            initialBalance: double.parse(_balanceCtrl.text.trim()),
            description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            tickerSymbol: _type == AssetType.investments && _tickerCtrl.text.trim().isNotEmpty
                ? _tickerCtrl.text.trim().toUpperCase()
                : null,
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            const Text('Add Asset', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
              style: const TextStyle(fontSize: 16),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AssetType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              dropdownColor: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              items: AssetType.values.map((t) {
                final label = switch (t) {
                  AssetType.cash => 'Cash',
                  AssetType.investments => 'Investments',
                  AssetType.savings => 'Savings',
                  AssetType.cards => 'Cards',
                  AssetType.loyalty => 'Loyalty Points',
                  AssetType.custom => 'Custom',
                };
                return DropdownMenuItem(value: t, child: Text(label));
              }).toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _balanceCtrl,
              decoration: const InputDecoration(labelText: 'Initial Balance'),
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
              decoration: const InputDecoration(labelText: 'Description (optional)'),
              style: const TextStyle(fontSize: 16),
            ),
            if (_type == AssetType.investments) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _tickerCtrl,
                decoration: const InputDecoration(labelText: 'Ticker Symbol (e.g. AAPL)'),
                style: const TextStyle(fontSize: 16),
                textCapitalization: TextCapitalization.characters,
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('Add Asset'),
            ),
          ],
        ),
      ),
    );
  }
}
