import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/stock_quote.dart';

class StockNotFoundException implements Exception {
  final String ticker;
  StockNotFoundException(this.ticker);
}

class ApiLimitException implements Exception {}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

class AlphaVantageService {
  final Dio _dio;
  static const _baseUrl = 'https://www.alphavantage.co/query';
  static const _keyPref = 'dollar_director_av_key';
  static const _countPref = 'dollar_director_av_daily_count';
  static const _countDatePref = 'dollar_director_av_count_date';

  AlphaVantageService(this._dio);

  String _cacheKey(String ticker) => 'dollar_director_stock_cache_$ticker';

  Future<String?> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPref);
  }

  Future<StockQuote?> getCachedQuote(String ticker) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey(ticker));
    if (cached == null) return null;
    final map = jsonDecode(cached) as Map<String, dynamic>;
    return StockQuote.fromJson(map);
  }

  Future<bool> isCacheStale(String ticker) async {
    final quote = await getCachedQuote(ticker);
    if (quote == null) return true;
    return DateTime.now().difference(quote.lastUpdated).inHours >= 24;
  }

  Future<void> _saveCache(String ticker, StockQuote quote) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey(ticker), jsonEncode(quote.toJson()));
  }

  Future<void> _incrementDailyCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();
    final storedDate = prefs.getString(_countDatePref);
    if (storedDate != today) {
      await prefs.setString(_countDatePref, today);
      await prefs.setInt(_countPref, 1);
    } else {
      final count = prefs.getInt(_countPref) ?? 0;
      await prefs.setInt(_countPref, count + 1);
    }
  }

  Future<int> getDailyCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();
    final storedDate = prefs.getString(_countDatePref);
    if (storedDate != today) return 0;
    return prefs.getInt(_countPref) ?? 0;
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<StockQuote> getQuote(String ticker) async {
    final apiKey = await _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw NetworkException('No API key configured');
    }

    try {
      final response = await _dio.get(_baseUrl, queryParameters: {
        'function': 'GLOBAL_QUOTE',
        'symbol': ticker,
        'apikey': apiKey,
      });

      final data = response.data as Map<String, dynamic>;

      if (data.containsKey('Information')) {
        throw ApiLimitException();
      }

      final globalQuote = data['Global Quote'] as Map<String, dynamic>?;
      if (globalQuote == null || globalQuote.isEmpty || !globalQuote.containsKey('05. price')) {
        throw StockNotFoundException(ticker);
      }

      final priceStr = globalQuote['05. price'] as String;
      final changePercentStr = (globalQuote['10. change percent'] as String).replaceAll('%', '');

      final quote = StockQuote(
        price: double.parse(priceStr),
        changePercent: double.parse(changePercentStr),
        lastUpdated: DateTime.now(),
      );

      await _saveCache(ticker, quote);
      await _incrementDailyCount();

      return quote;
    } on DioException catch (e) {
      throw NetworkException(e.message ?? 'Network error');
    }
  }
}
