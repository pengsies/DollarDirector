import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/settings_provider.dart';

class CurrencyText extends ConsumerWidget {
  final double amount;
  final TextStyle? style;
  final bool showSign;
  final bool colored;

  const CurrencyText(this.amount, {super.key, this.style, this.showSign = false, this.colored = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyNotifierProvider).valueOrNull ?? 'SGD';
    final symbol = currencySymbol(currency);
    final formatted = NumberFormat('#,##0.00').format(amount.abs());
    final sign = amount < 0 ? '-' : (showSign && amount > 0 ? '+' : '');
    Color? color;
    if (colored) {
      color = amount >= 0 ? const Color(0xFF00E5A0) : const Color(0xFFFF4D4D);
    }
    final effectiveStyle = color != null ? (style ?? const TextStyle()).copyWith(color: color) : style;
    return Text('$sign$symbol$formatted', style: effectiveStyle);
  }
}
