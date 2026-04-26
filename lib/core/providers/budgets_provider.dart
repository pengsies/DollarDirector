import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/budget.dart';
import 'database_provider.dart';
import 'transactions_provider.dart';

part 'budgets_provider.g.dart';

const _uuid = Uuid();

@riverpod
Stream<List<BudgetsTableData>> budgetsStream(BudgetsStreamRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.budgetsDao.watchAll();
}

(DateTime, DateTime) budgetPeriodRange(BudgetsTableData budget) {
  final now = DateTime.now();
  switch (BudgetPeriod.values.byName(budget.period)) {
    case BudgetPeriod.weekly:
      final start = now.subtract(Duration(days: now.weekday - 1));
      final startDay = DateTime(start.year, start.month, start.day);
      return (startDay, startDay.add(const Duration(days: 7)));
    case BudgetPeriod.monthly:
      return (DateTime(now.year, now.month, 1), DateTime(now.year, now.month + 1, 1));
    case BudgetPeriod.quarterly:
      final q = (now.month - 1) ~/ 3;
      return (DateTime(now.year, q * 3 + 1, 1), DateTime(now.year, q * 3 + 4, 1));
    case BudgetPeriod.annual:
      return (DateTime(now.year, 1, 1), DateTime(now.year + 1, 1, 1));
    case BudgetPeriod.custom:
      final days = budget.customDays ?? 30;
      return (now.subtract(Duration(days: days)), now);
  }
}

@riverpod
Future<double> budgetSpending(BudgetSpendingRef ref, String budgetId) async {
  final db = ref.watch(appDatabaseProvider);
  // Re-run when transactions change so spending stays in sync
  ref.watch(transactionsStreamProvider);
  final budget = await db.budgetsDao.getById(budgetId);
  if (budget == null) return 0;
  final (from, to) = budgetPeriodRange(budget);
  return db.transactionsDao.getSpendingByAssetInRange(budget.assetId, from, to);
}

@riverpod
class BudgetsNotifier extends _$BudgetsNotifier {
  @override
  Future<void> build() async {}

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> create({
    required String name,
    required String assetId,
    required String assetName,
    required double limitAmount,
    required BudgetPeriod period,
    int? customDays,
    required DateTime startDate,
  }) async {
    await _db.budgetsDao.insertBudget(BudgetsTableCompanion(
      id: Value(_uuid.v4()),
      name: Value(name),
      assetId: Value(assetId),
      assetName: Value(assetName),
      limitAmount: Value(limitAmount),
      period: Value(period.name),
      customDays: Value(customDays),
      startDate: Value(startDate),
      isActive: const Value(true),
      createdAt: Value(DateTime.now()),
    ));
  }

  Future<void> updateBudget({
    required String id,
    required String name,
    required String assetId,
    required String assetName,
    required double limitAmount,
    required BudgetPeriod period,
    int? customDays,
    required DateTime startDate,
  }) async {
    final existing = await _db.budgetsDao.getById(id);
    if (existing == null) return;
    await _db.budgetsDao.updateBudget(BudgetsTableCompanion(
      id: Value(id),
      name: Value(name),
      assetId: Value(assetId),
      assetName: Value(assetName),
      limitAmount: Value(limitAmount),
      period: Value(period.name),
      customDays: Value(customDays),
      startDate: Value(startDate),
      isActive: Value(existing.isActive),
      createdAt: Value(existing.createdAt),
    ));
  }

  Future<void> delete(String id) async {
    await _db.budgetsDao.deleteBudget(id);
  }

  Future<void> setActive(String id, bool active) async {
    await _db.budgetsDao.setActive(id, active);
  }
}
