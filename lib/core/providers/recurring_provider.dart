import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/recurring_transaction.dart';
import '../models/transaction.dart';
import 'database_provider.dart';

part 'recurring_provider.g.dart';

const _uuid = Uuid();

@riverpod
Stream<List<RecurringTransactionsTableData>> recurringStream(RecurringStreamRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.recurringTransactionsDao.watchAll();
}

@riverpod
class RecurringNotifier extends _$RecurringNotifier {
  @override
  Future<void> build() async {}

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> create({
    required String name,
    required String assetId,
    required TransactionType type,
    required double amount,
    required RecurringFrequency frequency,
    int? customDays,
    required DateTime startDate,
    String? conditionTriggerAssetId,
    TriggerType? conditionTriggerType,
  }) async {
    await _db.recurringTransactionsDao.insertRecurring(
      RecurringTransactionsTableCompanion(
        id: Value(_uuid.v4()),
        name: Value(name),
        assetId: Value(assetId),
        type: Value(type.name),
        amount: Value(amount),
        frequency: Value(frequency.name),
        customDays: Value(customDays),
        startDate: Value(startDate),
        conditionTriggerAssetId: Value(conditionTriggerAssetId),
        conditionTriggerType: Value(conditionTriggerType?.name),
        isActive: const Value(true),
      ),
    );
  }

  Future<void> updateRecurring({
    required String id,
    required String name,
    required String assetId,
    required TransactionType type,
    required double amount,
    required RecurringFrequency frequency,
    int? customDays,
    required DateTime startDate,
    String? conditionTriggerAssetId,
    TriggerType? conditionTriggerType,
  }) async {
    final existing = await _db.recurringTransactionsDao.getById(id);
    if (existing == null) return;
    await _db.recurringTransactionsDao.updateRecurring(
      RecurringTransactionsTableCompanion(
        id: Value(id),
        name: Value(name),
        assetId: Value(assetId),
        type: Value(type.name),
        amount: Value(amount),
        frequency: Value(frequency.name),
        customDays: Value(customDays),
        startDate: Value(startDate),
        lastExecutedAt: Value(existing.lastExecutedAt),
        conditionTriggerAssetId: Value(conditionTriggerAssetId),
        conditionTriggerType: Value(conditionTriggerType?.name),
        isActive: Value(existing.isActive),
      ),
    );
  }

  Future<void> delete(String id) => _db.recurringTransactionsDao.deleteRecurring(id);

  Future<void> setActive(String id, bool isActive) =>
      _db.recurringTransactionsDao.setActive(id, isActive);
}
