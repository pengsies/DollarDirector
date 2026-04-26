import 'package:freezed_annotation/freezed_annotation.dart';
import 'transaction.dart';

part 'recurring_transaction.freezed.dart';
part 'recurring_transaction.g.dart';

enum RecurringFrequency { daily, weekly, monthly, annual, custom }

enum TriggerType { increases, decreases }

@freezed
class RecurringCondition with _$RecurringCondition {
  const factory RecurringCondition({
    required String triggerAssetId,
    required TriggerType triggerType,
  }) = _RecurringCondition;

  factory RecurringCondition.fromJson(Map<String, dynamic> json) =>
      _$RecurringConditionFromJson(json);
}

@freezed
class RecurringTransaction with _$RecurringTransaction {
  const factory RecurringTransaction({
    required String id,
    required String name,
    required String assetId,
    required TransactionType type,
    required double amount,
    required RecurringFrequency frequency,
    int? customDays,
    required DateTime startDate,
    DateTime? lastExecutedAt,
    RecurringCondition? condition,
    required bool isActive,
  }) = _RecurringTransaction;

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) =>
      _$RecurringTransactionFromJson(json);
}
