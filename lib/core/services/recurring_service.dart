import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/recurring_transaction.dart';
import '../models/transaction.dart';

class RecurringService {
  final AppDatabase _db;
  static const _uuid = Uuid();

  RecurringService(this._db);

  Future<void> checkAndExecute() async {
    final actives = await _db.recurringTransactionsDao.getActive();
    final now = DateTime.now();

    for (final row in actives) {
      if (!_isDue(row, now)) continue;

      if (row.conditionTriggerAssetId != null && row.conditionTriggerType != null) {
        final met = await _isConditionMet(row, now);
        if (!met) continue;
      }

      await _execute(row, now);
    }
  }

  bool _isDue(RecurringTransactionsTableData row, DateTime now) {
    final last = row.lastExecutedAt;
    final start = row.startDate;
    final reference = last ?? start;

    if (now.isBefore(start)) return false;

    final frequency = RecurringFrequency.values.byName(row.frequency);
    switch (frequency) {
      case RecurringFrequency.daily:
        return now.difference(reference).inDays >= 1;
      case RecurringFrequency.weekly:
        return now.difference(reference).inDays >= 7;
      case RecurringFrequency.monthly:
        return _monthsElapsed(reference, now) >= 1;
      case RecurringFrequency.annual:
        return _monthsElapsed(reference, now) >= 12;
      case RecurringFrequency.custom:
        final days = row.customDays ?? 1;
        return now.difference(reference).inDays >= days;
    }
  }

  int _monthsElapsed(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + (to.month - from.month);
  }

  Future<bool> _isConditionMet(RecurringTransactionsTableData row, DateTime now) async {
    final triggerAssetId = row.conditionTriggerAssetId!;
    final triggerType = TriggerType.values.byName(row.conditionTriggerType!);
    final reference = row.lastExecutedAt ?? row.startDate;

    final asset = await _db.assetsDao.getById(triggerAssetId);
    if (asset == null) return false;

    final previousTxns = await _db.transactionsDao.getByAssetId(triggerAssetId);
    final recentTxns = previousTxns.where((t) => t.date.isAfter(reference)).toList();

    if (recentTxns.isEmpty) return false;

    double netChange = 0;
    for (final t in recentTxns) {
      final type = TransactionType.values.byName(t.type);
      if (type == TransactionType.add) {
        netChange += t.amount;
      } else if (type == TransactionType.subtract) {
        netChange -= t.amount;
      }
    }

    return triggerType == TriggerType.increases ? netChange > 0 : netChange < 0;
  }

  Future<void> _execute(RecurringTransactionsTableData row, DateTime now) async {
    final asset = await _db.assetsDao.getById(row.assetId);
    if (asset == null) return;

    final txnType = TransactionType.values.byName(row.type);
    final newBalance = txnType == TransactionType.add
        ? asset.balance + row.amount
        : asset.balance - row.amount;

    await _db.transactionsDao.insertTransaction(TransactionsTableCompanion(
      id: Value(_uuid.v4()),
      assetId: Value(row.assetId),
      assetName: Value(asset.name),
      type: Value(row.type),
      amount: Value(row.amount),
      description: Value('Recurring: ${row.name}'),
      date: Value(now),
    ));

    await _db.assetsDao.updateBalance(row.assetId, newBalance);
    await _db.recurringTransactionsDao.updateLastExecuted(row.id, now);
  }
}
