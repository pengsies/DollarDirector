import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../database/app_database.dart';
import 'database_provider.dart';

part 'transactions_provider.g.dart';

@riverpod
Stream<List<TransactionsTableData>> transactionsStream(TransactionsStreamRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.transactionsDao.watchAll();
}

@riverpod
Stream<List<TransactionsTableData>> transactionsByAsset(
    TransactionsByAssetRef ref, String assetId) {
  final db = ref.watch(appDatabaseProvider);
  return db.transactionsDao.watchByAssetId(assetId);
}
