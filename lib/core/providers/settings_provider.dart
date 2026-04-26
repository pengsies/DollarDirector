import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_provider.g.dart';

const _themeKey = 'dollar_director_theme';
const _currencyKey = 'dollar_director_currency';
const _userKey = 'dollar_director_user';
const _avKeyPref = 'dollar_director_av_key';

@Riverpod(keepAlive: true)
class ThemeNotifier extends _$ThemeNotifier {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey) == 'light';
  }

  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    final current = state.valueOrNull ?? false;
    final next = !current;
    await prefs.setString(_themeKey, next ? 'light' : 'dark');
    state = AsyncValue.data(next);
  }
}

@Riverpod(keepAlive: true)
class CurrencyNotifier extends _$CurrencyNotifier {
  @override
  Future<String> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? 'SGD';
  }

  Future<void> setCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);
    state = AsyncValue.data(currency);
  }
}

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<Map<String, dynamic>?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_userKey);
    if (json == null) return null;
    return jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> signIn(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {'email': email, 'signedInAt': DateTime.now().toIso8601String()};
    await prefs.setString(_userKey, jsonEncode(data));
    state = AsyncValue.data(data);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    state = const AsyncValue.data(null);
  }
}

@Riverpod(keepAlive: true)
class CategoriesNotifier extends _$CategoriesNotifier {
  static const _key = 'dollar_director_categories';

  @override
  Future<List<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
    if (json == null) return [];
    return (jsonDecode(json) as List).cast<String>();
  }

  Future<void> add(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final current = state.valueOrNull ?? [];
    final next = [...current, category];
    await prefs.setString(_key, jsonEncode(next));
    state = AsyncValue.data(next);
  }

  Future<void> remove(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final current = state.valueOrNull ?? [];
    final next = current.where((c) => c != category).toList();
    await prefs.setString(_key, jsonEncode(next));
    state = AsyncValue.data(next);
  }
}

@Riverpod(keepAlive: true)
class AvKeyNotifier extends _$AvKeyNotifier {
  @override
  Future<String?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_avKeyPref);
  }

  Future<void> setKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avKeyPref, key);
    state = AsyncValue.data(key);
  }
}

String currencySymbol(String currency) {
  switch (currency) {
    case 'USD':
      return '\$';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case 'JPY':
      return '¥';
    case 'SGD':
    default:
      return 'S\$';
  }
}
