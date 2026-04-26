// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RecurringConditionImpl _$$RecurringConditionImplFromJson(
  Map<String, dynamic> json,
) => _$RecurringConditionImpl(
  triggerAssetId: json['triggerAssetId'] as String,
  triggerType: $enumDecode(_$TriggerTypeEnumMap, json['triggerType']),
);

Map<String, dynamic> _$$RecurringConditionImplToJson(
  _$RecurringConditionImpl instance,
) => <String, dynamic>{
  'triggerAssetId': instance.triggerAssetId,
  'triggerType': _$TriggerTypeEnumMap[instance.triggerType]!,
};

const _$TriggerTypeEnumMap = {
  TriggerType.increases: 'increases',
  TriggerType.decreases: 'decreases',
};

_$RecurringTransactionImpl _$$RecurringTransactionImplFromJson(
  Map<String, dynamic> json,
) => _$RecurringTransactionImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  assetId: json['assetId'] as String,
  type: $enumDecode(_$TransactionTypeEnumMap, json['type']),
  amount: (json['amount'] as num).toDouble(),
  frequency: $enumDecode(_$RecurringFrequencyEnumMap, json['frequency']),
  customDays: (json['customDays'] as num?)?.toInt(),
  startDate: DateTime.parse(json['startDate'] as String),
  lastExecutedAt: json['lastExecutedAt'] == null
      ? null
      : DateTime.parse(json['lastExecutedAt'] as String),
  condition: json['condition'] == null
      ? null
      : RecurringCondition.fromJson(json['condition'] as Map<String, dynamic>),
  isActive: json['isActive'] as bool,
);

Map<String, dynamic> _$$RecurringTransactionImplToJson(
  _$RecurringTransactionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'assetId': instance.assetId,
  'type': _$TransactionTypeEnumMap[instance.type]!,
  'amount': instance.amount,
  'frequency': _$RecurringFrequencyEnumMap[instance.frequency]!,
  'customDays': instance.customDays,
  'startDate': instance.startDate.toIso8601String(),
  'lastExecutedAt': instance.lastExecutedAt?.toIso8601String(),
  'condition': instance.condition,
  'isActive': instance.isActive,
};

const _$TransactionTypeEnumMap = {
  TransactionType.add: 'add',
  TransactionType.subtract: 'subtract',
  TransactionType.accountCreated: 'accountCreated',
};

const _$RecurringFrequencyEnumMap = {
  RecurringFrequency.daily: 'daily',
  RecurringFrequency.weekly: 'weekly',
  RecurringFrequency.monthly: 'monthly',
  RecurringFrequency.annual: 'annual',
  RecurringFrequency.custom: 'custom',
};
