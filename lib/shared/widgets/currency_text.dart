import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/settings_provider.dart';

class CurrencyText extends ConsumerWidget {
  final double amount;
  final TextStyle? style;
  final bool showSign;

  const CurrencyText(this.amount, {super.key, this.style, this.showSign = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyNotifierProvider).valueOrNull ?? 'SGD';
    final symbol = currencySymbol(currency);
    final formatted = NumberFormat('#,##0.00').format(amount.abs());
    final sign = showSign && amount >= 0 ? '+' : '';
    return Text('$sign$symbol$formatted', style: style);
  }
}
