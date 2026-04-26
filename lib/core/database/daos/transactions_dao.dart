import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/transactions_table.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [TransactionsTable])
class TransactionsDao extends DatabaseAccessor<AppDatabase> with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  Stream<List<TransactionsTableData>> watchAll() =>
      (select(transactionsTable)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Future<List<TransactionsTableData>> getAll() =>
      (select(transactionsTable)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();

  Stream<List<TransactionsTableData>> watchByAssetId(String assetId) =>
      (select(transactionsTable)
            ..where((t) => t.assetId.equals(assetId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<TransactionsTableData>> getByAssetId(String assetId) =>
      (select(transactionsTable)..where((t) => t.assetId.equals(assetId))).get();

  Future<List<TransactionsTableData>> getByDateRange(DateTime from, DateTime to) =>
      (select(transactionsTable)
            ..where((t) => t.date.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Future<List<TransactionsTableData>> getByType(String type) =>
      (select(transactionsTable)..where((t) => t.type.equals(type))).get();

  Future<int> insertTransaction(TransactionsTableCompanion entry) =>
      into(transactionsTable).insert(entry);

  Future<int> deleteTransaction(String id) =>
      (delete(transactionsTable)..where((t) => t.id.equals(id))).go();

  Future<int> deleteByAssetId(String assetId) =>
      (delete(transactionsTable)..where((t) => t.assetId.equals(assetId))).go();

  Future<double> getSpendingByAssetInRange(
      String assetId, DateTime from, DateTime to) async {
    final rows = await (select(transactionsTable)
          ..where((t) =>
              t.assetId.equals(assetId) &
              t.type.equals('subtract') &
              t.date.isBetweenValues(from, to)))
        .get();
    return rows.fold<double>(0.0, (sum, t) => sum + t.amount);
  }
}
