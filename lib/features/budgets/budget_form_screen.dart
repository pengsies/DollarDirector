import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/budget.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/budgets_provider.dart';
import '../../core/providers/database_provider.dart';
import '../../core/theme/app_theme.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  final String? editId;
  const BudgetFormScreen({super.key, this.editId});

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  final _customDaysCtrl = TextEditingController();

  String? _assetId;
  String? _assetName;
  BudgetPeriod _period = BudgetPeriod.monthly;
  DateTime _startDate = DateTime.now();
  bool _loading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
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
    final row = await db.budgetsDao.getById(widget.editId!);
    if (row == null || !mounted) return;
    setState(() {
      _nameCtrl.text = row.name;
      _limitCtrl.text = row.limitAmount.toString();
      _assetId = row.assetId;
      _assetName = row.assetName;
      _period = BudgetPeriod.values.byName(row.period);
      if (row.customDays != null) _customDaysCtrl.text = row.customDays.toString();
      _startDate = row.startDate;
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
        const SnackBar(content: Text('Select an account')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final notifier = ref.read(budgetsNotifierProvider.notifier);
      final limit = double.parse(_limitCtrl.text.trim());
      final customDays = _period == BudgetPeriod.custom
          ? int.tryParse(_customDaysCtrl.text.trim())
          : null;

      if (widget.editId != null) {
        await notifier.updateBudget(
          id: widget.editId!,
          name: _nameCtrl.text.trim(),
          assetId: _assetId!,
          assetName: _assetName!,
          limitAmount: limit,
          period: _period,
          customDays: customDays,
          startDate: _startDate,
        );
      } else {
        await notifier.create(
          name: _nameCtrl.text.trim(),
          assetId: _assetId!,
          assetName: _assetName!,
          limitAmount: limit,
          period: _period,
          customDays: customDays,
          startDate: _startDate,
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
        title: Text(isEdit ? 'Edit Budget' : 'Add Budget'),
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
                decoration: const InputDecoration(labelText: 'Budget name'),
                style: const TextStyle(fontSize: 16),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              assetsAsync.when(
                data: (assets) => DropdownButtonFormField<String>(
                  value: _assetId,
                  decoration: const InputDecoration(labelText: 'Account'),
                  dropdownColor: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  items: assets
                      .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    final asset = assets.firstWhere((a) => a.id == v);
                    setState(() {
                      _assetId = v;
                      _assetName = asset.name;
                    });
                  },
                  validator: (v) => v == null ? 'Select an account' : null,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _limitCtrl,
                decoration: const InputDecoration(labelText: 'Spending limit'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 16),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v.trim()) == null) return 'Invalid number';
                  if ((double.tryParse(v.trim()) ?? 0) <= 0) return 'Must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<BudgetPeriod>(
                value: _period,
                decoration: const InputDecoration(labelText: 'Period'),
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                items: BudgetPeriod.values
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(budgetPeriodLabel(p)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _period = v!),
              ),
              if (_period == BudgetPeriod.custom) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customDaysCtrl,
                  decoration: const InputDecoration(labelText: 'Number of days'),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 16),
                  validator: (v) {
                    if (_period != BudgetPeriod.custom) return null;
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
                  decoration: const InputDecoration(labelText: 'Start date'),
                  child: Text(
                    '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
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
                          ? const SizedBox(
                              height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            )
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
