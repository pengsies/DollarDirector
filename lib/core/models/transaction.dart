import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

enum TransactionType { add, subtract, accountCreated }

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String assetId,
    required String assetName,
    required TransactionType type,
    required double amount,
    required String description,
    required DateTime date,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
}
