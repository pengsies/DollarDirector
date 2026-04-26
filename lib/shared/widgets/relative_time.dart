import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class RelativeTime extends StatelessWidget {
  final DateTime date;
  final TextStyle? style;

  const RelativeTime(this.date, {super.key, this.style});

  String _format() {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _format(),
      style: style ?? const TextStyle(fontSize: 12, color: AppColors.textSecondary),
    );
  }
}
