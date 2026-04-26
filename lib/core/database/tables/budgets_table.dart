import 'package:drift/drift.dart';

class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get assetId => text()();
  TextColumn get assetName => text()();
  RealColumn get limitAmount => real()();
  TextColumn get period => text()();
  IntColumn get customDays => integer().nullable()();
  DateTimeColumn get startDate => dateTime()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
