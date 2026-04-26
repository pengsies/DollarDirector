import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/budgets_table.dart';

part 'budgets_dao.g.dart';

@DriftAccessor(tables: [BudgetsTable])
class BudgetsDao extends DatabaseAccessor<AppDatabase> with _$BudgetsDaoMixin {
  BudgetsDao(super.db);

  Stream<List<BudgetsTableData>> watchAll() =>
      (select(budgetsTable)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<BudgetsTableData?> getById(String id) =>
      (select(budgetsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertBudget(BudgetsTableCompanion entry) =>
      into(budgetsTable).insert(entry);

  Future<bool> updateBudget(BudgetsTableCompanion entry) =>
      update(budgetsTable).replace(entry);

  Future<int> deleteBudget(String id) =>
      (delete(budgetsTable)..where((t) => t.id.equals(id))).go();

  Future<void> setActive(String id, bool active) =>
      (update(budgetsTable)..where((t) => t.id.equals(id)))
          .write(BudgetsTableCompanion(isActive: Value(active)));
}
