import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'tables/assets_table.dart';
import 'tables/transactions_table.dart';
import 'tables/recurring_transactions_table.dart';
import 'tables/budgets_table.dart';
import 'daos/assets_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/recurring_transactions_dao.dart';
import 'daos/budgets_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [AssetsTable, TransactionsTable, RecurringTransactionsTable, BudgetsTable],
  daos: [AssetsDao, TransactionsDao, RecurringTransactionsDao, BudgetsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(budgetsTable);
      }
    },
  );

  Future<void> deleteEverything() async {
    await delete(assetsTable).go();
    await delete(transactionsTable).go();
    await delete(recurringTransactionsTable).go();
    await delete(budgetsTable).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'dollar_director.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
