import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'tables/assets_table.dart';
import 'tables/transactions_table.dart';
import 'tables/recurring_transactions_table.dart';
import 'daos/assets_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/recurring_transactions_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [AssetsTable, TransactionsTable, RecurringTransactionsTable],
  daos: [AssetsDao, TransactionsDao, RecurringTransactionsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  Future<void> deleteEverything() async {
    await delete(assetsTable).go();
    await delete(transactionsTable).go();
    await delete(recurringTransactionsTable).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'dollar_director.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
