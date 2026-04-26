import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/recurring_transaction.dart';
import '../../core/models/transaction.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/database_provider.dart';
import '../../core/providers/recurring_provider.dart';
import '../../core/theme/app_theme.dart';

class RecurringFormScreen extends ConsumerStatefulWidget {
  final String? editId;
  const RecurringFormScreen({super.key, this.editId});

  @override
  ConsumerState<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends ConsumerState<RecurringFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _customDaysCtrl = TextEditingController();

  String? _assetId;
  TransactionType _type = TransactionType.add;
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  DateTime _startDate = DateTime.now();
  bool _hasCondition = false;
  String? _conditionAssetId;
  TriggerType _triggerType = TriggerType.increases;
  bool _loading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _customDaysCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    if (_initialized || widget.editId == null) {
      _initialized = true;
      return;
    }
    _initialized = true;
    final db = ref.read(appDatabaseProvider);
    final row = await db.recurringTransactionsDao.getById(widget.editId!);
    if (row == null || !mounted) return;
    setState(() {
      _nameCtrl.text = row.name;
      _amountCtrl.text = row.amount.toString();
      _assetId = row.assetId;
      _type = TransactionType.values.byName(row.type);
      _frequency = RecurringFrequency.values.byName(row.frequency);
      if (row.customDays != null) _customDaysCtrl.text = row.customDays.toString();
      _startDate = row.startDate;
      if (row.conditionTriggerAssetId != null) {
        _hasCondition = true;
        _conditionAssetId = row.conditionTriggerAssetId;
        _triggerType = TriggerType.values.byName(row.conditionTriggerType!);
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_assetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an asset')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final notifier = ref.read(recurringNotifierProvider.notifier);
      final amount = double.parse(_amountCtrl.text.trim());
      final customDays = _frequency == RecurringFrequency.custom
          ? int.tryParse(_customDaysCtrl.text.trim())
          : null;

      if (widget.editId != null) {
        await notifier.updateRecurring(
          id: widget.editId!,
          name: _nameCtrl.text.trim(),
          assetId: _assetId!,
          type: _type,
          amount: amount,
          frequency: _frequency,
          customDays: customDays,
          startDate: _startDate,
          conditionTriggerAssetId: _hasCondition ? _conditionAssetId : null,
          conditionTriggerType: _hasCondition ? _triggerType : null,
        );
      } else {
        await notifier.create(
          name: _nameCtrl.text.trim(),
          assetId: _assetId!,
          type: _type,
          amount: amount,
          frequency: _frequency,
          customDays: customDays,
          startDate: _startDate,
          conditionTriggerAssetId: _hasCondition ? _conditionAssetId : null,
          conditionTriggerType: _hasCondition ? _triggerType : null,
        );
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _loadExisting();
    final assetsAsync = ref.watch(assetsStreamProvider);
    final isEdit = widget.editId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Recurring' : 'Add Recurring'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                style: const TextStyle(fontSize: 16),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              assetsAsync.when(
                data: (assets) => DropdownButtonFormField<String>(
                  value: _assetId,
                  decoration: const InputDecoration(labelText: 'Asset'),
                  dropdownColor: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  items: assets.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (v) => setState(() => _assetId = v),
                  validator: (v) => v == null ? 'Select an asset' : null,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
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
              DropdownButtonFormField<RecurringFrequency>(
                value: _frequency,
                decoration: const InputDecoration(labelText: 'Frequency'),
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                items: const [
                  DropdownMenuItem(value: RecurringFrequency.daily, child: Text('Daily')),
                  DropdownMenuItem(value: RecurringFrequency.weekly, child: Text('Weekly')),
                  DropdownMenuItem(value: RecurringFrequency.monthly, child: Text('Monthly')),
                  DropdownMenuItem(value: RecurringFrequency.annual, child: Text('Annual')),
                  DropdownMenuItem(value: RecurringFrequency.custom, child: Text('Custom')),
                ],
                onChanged: (v) => setState(() => _frequency = v!),
              ),
              if (_frequency == RecurringFrequency.custom) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customDaysCtrl,
                  decoration: const InputDecoration(labelText: 'Every X days'),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 16),
                  validator: (v) {
                    if (_frequency != RecurringFrequency.custom) return null;
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (int.tryParse(v.trim()) == null) return 'Enter a whole number';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Start Date'),
                  child: Text(
                    '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Switch(
                    value: _hasCondition,
                    onChanged: (v) => setState(() => _hasCondition = v),
                  ),
                  const SizedBox(width: 8),
                  const Text('Add condition', style: TextStyle(fontSize: 14)),
                ],
              ),
              if (_hasCondition) ...[
                const SizedBox(height: 12),
                assetsAsync.when(
                  data: (assets) => DropdownButtonFormField<String>(
                    value: _conditionAssetId,
                    decoration: const InputDecoration(labelText: 'Trigger when asset'),
                    dropdownColor: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    items: assets.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                    onChanged: (v) => setState(() => _conditionAssetId = v),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TriggerType>(
                  value: _triggerType,
                  decoration: const InputDecoration(labelText: 'Event type'),
                  dropdownColor: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  items: const [
                    DropdownMenuItem(value: TriggerType.increases, child: Text('increases')),
                    DropdownMenuItem(value: TriggerType.decreases, child: Text('decreases')),
                  ],
                  onChanged: (v) => setState(() => _triggerType = v!),
                ),
                if (_conditionAssetId != null) ...[
                  const SizedBox(height: 8),
                  assetsAsync.when(
                    data: (assets) {
                      final name = assets
                          .where((a) => a.id == _conditionAssetId)
                          .map((a) => a.name)
                          .firstOrNull ?? '';
                      return Text(
                        'Condition: $name ${_triggerType.name}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _hasCondition = false;
                      _conditionAssetId = null;
                    }),
                    child: const Text('Remove condition'),
                  ),
                ],
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                          : Text(isEdit ? 'Save' : 'Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
