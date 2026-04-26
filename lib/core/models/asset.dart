import 'package:freezed_annotation/freezed_annotation.dart';

part 'asset.freezed.dart';
part 'asset.g.dart';

enum AssetType { cash, investments, savings, cards, loyalty, custom }

@freezed
class Asset with _$Asset {
  const factory Asset({
    required String id,
    required String name,
    required AssetType type,
    required double balance,
    String? description,
    String? tickerSymbol,
    required DateTime createdAt,
  }) = _Asset;

  factory Asset.fromJson(Map<String, dynamic> json) => _$AssetFromJson(json);
}
