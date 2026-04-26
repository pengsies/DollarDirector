import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/recurring_transactions_table.dart';

part 'recurring_transactions_dao.g.dart';

@DriftAccessor(tables: [RecurringTransactionsTable])
class RecurringTransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$RecurringTransactionsDaoMixin {
  RecurringTransactionsDao(super.db);

  Stream<List<RecurringTransactionsTableData>> watchAll() =>
      select(recurringTransactionsTable).watch();

  Future<List<RecurringTransactionsTableData>> getAll() =>
      select(recurringTransactionsTable).get();

  Future<List<RecurringTransactionsTableData>> getActive() =>
      (select(recurringTransactionsTable)..where((t) => t.isActive.equals(true))).get();

  Future<RecurringTransactionsTableData?> getById(String id) =>
      (select(recurringTransactionsTable)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<int> insertRecurring(RecurringTransactionsTableCompanion entry) =>
      into(recurringTransactionsTable).insert(entry);

  Future<bool> updateRecurring(RecurringTransactionsTableCompanion entry) =>
      update(recurringTransactionsTable).replace(entry);

  Future<int> deleteRecurring(String id) =>
      (delete(recurringTransactionsTable)..where((t) => t.id.equals(id))).go();

  Future<void> updateLastExecuted(String id, DateTime at) =>
      (update(recurringTransactionsTable)..where((t) => t.id.equals(id)))
          .write(RecurringTransactionsTableCompanion(lastExecutedAt: Value(at)));

  Future<void> setActive(String id, bool isActive) =>
      (update(recurringTransactionsTable)..where((t) => t.id.equals(id)))
          .write(RecurringTransactionsTableCompanion(isActive: Value(isActive)));
}
