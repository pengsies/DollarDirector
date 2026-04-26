// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AssetImpl _$$AssetImplFromJson(Map<String, dynamic> json) => _$AssetImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$AssetTypeEnumMap, json['type']),
  balance: (json['balance'] as num).toDouble(),
  description: json['description'] as String?,
  tickerSymbol: json['tickerSymbol'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$AssetImplToJson(_$AssetImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$AssetTypeEnumMap[instance.type]!,
      'balance': instance.balance,
      'description': instance.description,
      'tickerSymbol': instance.tickerSymbol,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$AssetTypeEnumMap = {
  AssetType.cash: 'cash',
  AssetType.investments: 'investments',
  AssetType.savings: 'savings',
  AssetType.cards: 'cards',
  AssetType.loyalty: 'loyalty',
  AssetType.custom: 'custom',
};
