import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_quote.freezed.dart';
part 'stock_quote.g.dart';

@freezed
class StockQuote with _$StockQuote {
  const factory StockQuote({
    required double price,
    required double changePercent,
    required DateTime lastUpdated,
  }) = _StockQuote;

  factory StockQuote.fromJson(Map<String, dynamic> json) => _$StockQuoteFromJson(json);
}
