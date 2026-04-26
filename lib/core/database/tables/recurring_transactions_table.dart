import 'package:drift/drift.dart';

class RecurringTransactionsTable extends Table {
  @override
  String get tableName => 'recurring_transactions';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get assetId => text()();
  TextColumn get type => text()();
  RealColumn get amount => real()();
  TextColumn get frequency => text()();
  IntColumn get customDays => integer().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get lastExecutedAt => dateTime().nullable()();
  TextColumn get conditionTriggerAssetId => text().nullable()();
  TextColumn get conditionTriggerType => text().nullable()();
  BoolColumn get isActive => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}
