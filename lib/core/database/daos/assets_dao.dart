import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/assets_table.dart';

part 'assets_dao.g.dart';

@DriftAccessor(tables: [AssetsTable])
class AssetsDao extends DatabaseAccessor<AppDatabase> with _$AssetsDaoMixin {
  AssetsDao(super.db);

  Stream<List<AssetsTableData>> watchAll() =>
      select(assetsTable).watch();

  Future<List<AssetsTableData>> getAll() =>
      select(assetsTable).get();

  Future<AssetsTableData?> getById(String id) =>
      (select(assetsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertAsset(AssetsTableCompanion entry) =>
      into(assetsTable).insert(entry);

  Future<bool> updateAsset(AssetsTableCompanion entry) =>
      update(assetsTable).replace(entry);

  Future<int> deleteAsset(String id) =>
      (delete(assetsTable)..where((t) => t.id.equals(id))).go();

  Future<void> updateBalance(String id, double newBalance) =>
      (update(assetsTable)..where((t) => t.id.equals(id)))
          .write(AssetsTableCompanion(balance: Value(newBalance)));
}
