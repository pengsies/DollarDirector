import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/stock_quote.dart';
import '../services/alpha_vantage_service.dart';

part 'stock_provider.g.dart';

@Riverpod(keepAlive: true)
AlphaVantageService alphaVantageService(AlphaVantageServiceRef ref) {
  return AlphaVantageService(Dio());
}

@riverpod
class StockQuoteNotifier extends _$StockQuoteNotifier {
  @override
  Future<StockQuote?> build(String ticker) async {
    final svc = ref.watch(alphaVantageServiceProvider);
    final isStale = await svc.isCacheStale(ticker);
    if (!isStale) {
      return svc.getCachedQuote(ticker);
    }
    return _fetch(ticker);
  }

  Future<StockQuote?> _fetch(String ticker) async {
    final svc = ref.read(alphaVantageServiceProvider);
    return svc.getQuote(ticker);
  }

  Future<void> refresh(String ticker) async {
    state = const AsyncValue.loading();
    final svc = ref.read(alphaVantageServiceProvider);
    state = await AsyncValue.guard(() => svc.getQuote(ticker));
  }
}
