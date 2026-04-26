import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _accentKey = 'dollar_director_accent';

const kAccentPresets = [
  Color(0xFF00E5A0),
  Color(0xFF4D9FFF),
  Color(0xFFB06EFF),
  Color(0xFFFF9F4D),
  Color(0xFFFF4D9F),
  Color(0xFFFF4D4D),
  Color(0xFFFFE14D),
  Color(0xFF4DFFE5),
];

class AccentColorNotifier extends StateNotifier<Color> {
  AccentColorNotifier() : super(kAccentPresets[0]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getInt(_accentKey);
    if (raw != null) state = Color(raw);
  }

  Future<void> setColor(Color color) async {
    state = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, color.value);
  }
}

final accentColorProvider = StateNotifierProvider<AccentColorNotifier, Color>(
  (_) => AccentColorNotifier(),
);
