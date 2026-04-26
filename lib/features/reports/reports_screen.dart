import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/transactions_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/currency_text.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _period = '30D';
  int? _touchedPieIndex;

  DateTime _fromDate() {
    final now = DateTime.now();
    return switch (_period) {
      '7D' => now.subtract(const Duration(days: 7)),
      '30D' => now.subtract(const Duration(days: 30)),
      '90D' => now.subtract(const Duration(days: 90)),
      '1Y' => now.subtract(const Duration(days: 365)),
      _ => DateTime(2000),
    };
  }

  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionsStreamProvider);
    final assetsAsync = ref.watch(assetsStreamProvider);
    final currency = ref.watch(currencyNotifierProvider).valueOrNull ?? 'SGD';
    final symbol = currencySymbol(currency);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: txnsAsync.when(
        data: (allTxns) {
          final from = _fromDate();
          final txns = allTxns.where((t) => t.date.isAfter(from)).toList();

          final inflow = txns.where((t) => t.type == 'add').fold(0.0, (s, t) => s + t.amount);
          final outflow = txns.where((t) => t.type == 'subtract').fold(0.0, (s, t) => s + t.amount);
          final net = inflow - outflow;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Period filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['7D', '30D', '90D', '1Y', 'All'].map((p) {
                    final selected = p == _period;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _period = p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: selected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            p,
                            style: TextStyle(
                              fontSize: 13,
                              color: selected ? Colors.black : AppColors.textSecondary,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Summary cards
              Row(
                children: [
                  Expanded(child: _StatCard(label: 'Net', amount: net, symbol: symbol)),
                  const SizedBox(width: 8),
                  Expanded(child: _StatCard(label: 'Inflow', amount: inflow, symbol: symbol, color: AppColors.success)),
                  const SizedBox(width: 8),
                  Expanded(child: _StatCard(label: 'Outflow', amount: outflow, symbol: symbol, color: AppColors.danger)),
                ],
              ),
              const SizedBox(height: 20),

              // Monthly trend chart
              const Text('Monthly Trends', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              _MonthlyTrendChart(transactions: txns),
              const SizedBox(height: 20),

              // Asset distribution pie chart
              const Text('Asset Distribution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              assetsAsync.when(
                data: (assets) => _AssetPieChart(
                  assets: assets,
                  touchedIndex: _touchedPieIndex,
                  onTouch: (i) => setState(() => _touchedPieIndex = i),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 20),

              // Top sources
              const Text('Top Sources', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              _TopSources(transactions: txns, symbol: symbol),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double amount;
  final String symbol;
  final Color? color;
  const _StatCard({required this.label, required this.amount, required this.symbol, this.color});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          CurrencyText(amount, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class _MonthlyTrendChart extends StatelessWidget {
  final List transactions;
  const _MonthlyTrendChart({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i));

    final inflowSpots = <FlSpot>[];
    final outflowSpots = <FlSpot>[];

    for (int i = 0; i < months.length; i++) {
      final month = months[i];
      final next = DateTime(month.year, month.month + 1);
      final monthTxns = transactions.where((t) => !t.date.isBefore(month) && t.date.isBefore(next));
      double inf = 0, out = 0;
      for (final t in monthTxns) {
        if (t.type == 'add') inf += t.amount as double;
        if (t.type == 'subtract') out += t.amount as double;
      }
      inflowSpots.add(FlSpot(i.toDouble(), inf));
      outflowSpots.add(FlSpot(i.toDouble(), out));
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
      child: SizedBox(
        height: 160,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= months.length) return const SizedBox.shrink();
                    return Text(DateFormat('MMM').format(months[idx]),
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary));
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (spots) => spots.map((s) {
                  final isInflow = s.barIndex == 0;
                  return LineTooltipItem(
                    s.y.toStringAsFixed(2),
                    TextStyle(color: isInflow ? AppColors.success : AppColors.danger, fontSize: 12),
                  );
                }).toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: inflowSpots,
                isCurved: false,
                color: AppColors.success,
                barWidth: 2,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: false),
              ),
              LineChartBarData(
                spots: outflowSpots,
                isCurved: false,
                color: AppColors.danger,
                barWidth: 2,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssetPieChart extends StatelessWidget {
  final List assets;
  final int? touchedIndex;
  final ValueChanged<int?> onTouch;

  const _AssetPieChart({required this.assets, required this.touchedIndex, required this.onTouch});

  static const _typeColors = {
    'cash': Color(0xFF4D9FFF),
    'investments': Color(0xFF00E5A0),
    'savings': Color(0xFFFFD700),
    'cards': Color(0xFFFF4D4D),
    'loyalty': Color(0xFFFF8C00),
    'custom': Color(0xFF9B59B6),
  };

  @override
  Widget build(BuildContext context) {
    final typeBalances = <String, double>{};
    for (final a in assets) {
      typeBalances[a.type as String] = (typeBalances[a.type] ?? 0) + (a.balance as double);
    }
    final total = typeBalances.values.fold(0.0, (s, v) => s + v);
    if (total == 0) {
      return const AppCard(child: Center(child: Text('No data', style: TextStyle(color: AppColors.textSecondary))));
    }

    final entries = typeBalances.entries.toList();
    String? touchedLabel;
    double? touchedPct;
    if (touchedIndex != null && touchedIndex! < entries.length) {
      final e = entries[touchedIndex!];
      touchedLabel = e.key[0].toUpperCase() + e.key.substring(1);
      touchedPct = (e.value / total * 100);
    }

    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((entry) {
                  final i = entry.key;
                  final e = entry.value;
                  final isTouched = i == touchedIndex;
                  return PieChartSectionData(
                    value: e.value,
                    color: _typeColors[e.key] ?? AppColors.textSecondary,
                    radius: isTouched ? 70 : 60,
                    title: '',
                    borderSide: isTouched
                        ? const BorderSide(color: Colors.white, width: 2)
                        : BorderSide.none,
                  );
                }).toList(),
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (event is FlTapUpEvent) {
                      final idx = response?.touchedSection?.touchedSectionIndex;
                      onTouch(idx == touchedIndex ? null : idx);
                    }
                  },
                ),
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          if (touchedLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '$touchedLabel: ${touchedPct!.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopSources extends StatelessWidget {
  final List transactions;
  final String symbol;
  const _TopSources({required this.transactions, required this.symbol});

  @override
  Widget build(BuildContext context) {
    final inflowByAsset = <String, double>{};
    final outflowByAsset = <String, double>{};

    for (final t in transactions) {
      if (t.type == 'add') {
        inflowByAsset[t.assetName as String] = (inflowByAsset[t.assetName] ?? 0) + (t.amount as double);
      } else if (t.type == 'subtract') {
        outflowByAsset[t.assetName as String] = (outflowByAsset[t.assetName] ?? 0) + (t.amount as double);
      }
    }

    final totalIn = inflowByAsset.values.fold(0.0, (s, v) => s + v);
    final totalOut = outflowByAsset.values.fold(0.0, (s, v) => s + v);

    final topIn = (inflowByAsset.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3);
    final topOut = (outflowByAsset.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inflow', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        if (topIn.isEmpty)
          const Text('No inflow data', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
        else
          ...topIn.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(e.key, style: const TextStyle(fontSize: 13))),
                    Text(
                      totalIn > 0 ? '${(e.value / totalIn * 100).toStringAsFixed(1)}%' : '-',
                      style: const TextStyle(fontSize: 13, color: AppColors.success),
                    ),
                  ],
                ),
              )),
        const SizedBox(height: 12),
        const Text('Outflow', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        if (topOut.isEmpty)
          const Text('No outflow data', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
        else
          ...topOut.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(e.key, style: const TextStyle(fontSize: 13))),
                    Text(
                      totalOut > 0 ? '${(e.value / totalOut * 100).toStringAsFixed(1)}%' : '-',
                      style: const TextStyle(fontSize: 13, color: AppColors.danger),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
