import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/database/app_database.dart';
import '../../core/models/asset.dart';
import '../../core/models/transaction.dart';
import '../../core/providers/assets_provider.dart';
import '../../core/providers/transactions_provider.dart';
import '../../core/providers/stock_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/alpha_vantage_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/currency_text.dart';
import '../../shared/widgets/relative_time.dart';
import '../../shared/widgets/empty_state.dart';

class AssetDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const AssetDetailScreen({super.key, required this.id});

  @override
  ConsumerState<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends ConsumerState<AssetDetailScreen> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TransactionType _txnType = TransactionType.add;
  String? _formError;
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _addTransaction(AssetsTableData asset) async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _formError = 'Enter a valid amount');
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _formError = 'Description required');
      return;
    }
    setState(() { _formError = null; _submitting = true; });
    try {
      await ref.read(assetsNotifierProvider.notifier).addTransaction(
            assetId: asset.id,
            assetName: asset.name,
            type: _txnType,
            amount: amount,
            description: _descCtrl.text.trim(),
          );
      _amountCtrl.clear();
      _descCtrl.clear();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetAsync = ref.watch(assetsStreamProvider).whenData(
      (list) => list.where((a) => a.id == widget.id).firstOrNull,
    );
    final txnsAsync = ref.watch(transactionsByAssetProvider(widget.id));

    return assetAsync.when(
      data: (asset) {
        if (asset == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Asset not found')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(asset.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Balance card
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Balance', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    CurrencyText(asset.balance, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), colored: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Investment stock price
              if (asset.type == AssetType.investments.name && asset.tickerSymbol != null)
                _StockPriceCard(ticker: asset.tickerSymbol!),

              const SizedBox(height: 12),

              // Monthly trend chart
              txnsAsync.when(
                data: (txns) => _MonthlyTrendChart(transactions: txns),
                loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text('Chart error: $e'),
              ),
              const SizedBox(height: 20),

              // Add transaction form
              const Text('Add Transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              DropdownButtonFormField<TransactionType>(
                value: _txnType,
                decoration: const InputDecoration(labelText: 'Type'),
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                items: const [
                  DropdownMenuItem(value: TransactionType.add, child: Text('Add')),
                  DropdownMenuItem(value: TransactionType.subtract, child: Text('Subtract')),
                ],
                onChanged: (v) => setState(() => _txnType = v!),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                style: const TextStyle(fontSize: 16),
              ),
              if (_formError != null) ...[
                const SizedBox(height: 6),
                Text(_formError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _submitting ? null : () => _addTransaction(asset),
                child: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('Add Transaction'),
              ),
              const SizedBox(height: 24),

              // Transaction history
              const Text('Transaction History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              txnsAsync.when(
                data: (txns) => txns.isEmpty
                    ? const EmptyState('No transactions yet.')
                    : Column(
                        children: txns.map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TransactionTile(txn: t),
                        )).toList(),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}

class _StockPriceCard extends ConsumerWidget {
  final String ticker;
  const _StockPriceCard({required this.ticker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteAsync = ref.watch(stockQuoteNotifierProvider(ticker));
    final avKeyAsync = ref.watch(avKeyNotifierProvider);
    final hasKey = avKeyAsync.valueOrNull?.isNotEmpty == true;

    if (!hasKey) {
      return AppCard(
        child: const Text(
          'Add your Alpha Vantage API key in Settings to see live prices',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(ticker, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              quoteAsync.isLoading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(
                      icon: const Icon(Icons.refresh, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => ref.read(stockQuoteNotifierProvider(ticker).notifier).refresh(ticker),
                    ),
            ],
          ),
          const SizedBox(height: 6),
          quoteAsync.when(
            data: (quote) {
              if (quote == null) {
                return Row(
                  children: [
                    const Text('Price unavailable', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => ref.read(stockQuoteNotifierProvider(ticker).notifier).refresh(ticker),
                      child: const Text('Retry', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                );
              }
              final isStale = DateTime.now().difference(quote.lastUpdated).inHours >= 24;
              final changeColor = quote.changePercent >= 0 ? AppColors.success : AppColors.danger;
              return Row(
                children: [
                  Text(
                    '\$${quote.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${quote.changePercent >= 0 ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                    style: TextStyle(fontSize: 13, color: changeColor),
                  ),
                  if (isStale) ...[
                    const SizedBox(width: 6),
                    const Text('(stale)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                  const Spacer(),
                  Text(
                    DateFormat('MMM d, HH:mm').format(quote.lastUpdated),
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (e, _) {
              if (e is ApiLimitException) {
                return const Text('API limit reached. Try again tomorrow.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13));
              }
              return const Text('Price unavailable. Showing last known data.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13));
            },
          ),
        ],
      ),
    );
  }
}

class _MonthlyTrendChart extends StatelessWidget {
  final List<TransactionsTableData> transactions;
  const _MonthlyTrendChart({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - 5 + i, 1);
      return DateTime(d.year, d.month);
    });

    // Build cumulative balance per month
    double running = 0;
    final spots = <FlSpot>[];
    for (int i = 0; i < months.length; i++) {
      final month = months[i];
      final next = DateTime(month.year, month.month + 1);
      final monthTxns = transactions.where((t) => !t.date.isBefore(month) && t.date.isBefore(next));
      for (final t in monthTxns) {
        final type = TransactionType.values.byName(t.type);
        if (type == TransactionType.add || type == TransactionType.accountCreated) {
          running += t.amount;
        } else {
          running -= t.amount;
        }
      }
      spots.add(FlSpot(i.toDouble(), running));
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('6-Month Trend', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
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
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= months.length) return const SizedBox.shrink();
                        return Text(
                          DateFormat('MMM').format(months[idx]),
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: false,
                    color: AppColors.primary,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionsTableData txn;
  const _TransactionTile({required this.txn});

  @override
  Widget build(BuildContext context) {
    final type = TransactionType.values.byName(txn.type);
    Color chipColor;
    String typeLabel;
    switch (type) {
      case TransactionType.add:
        chipColor = AppColors.success;
        typeLabel = 'Add';
      case TransactionType.subtract:
        chipColor = AppColors.danger;
        typeLabel = 'Subtract';
      case TransactionType.accountCreated:
        chipColor = AppColors.info;
        typeLabel = 'Created';
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: chipColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: chipColor.withValues(alpha: 0.4)),
            ),
            child: Text(typeLabel, style: TextStyle(fontSize: 11, color: chipColor)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(txn.description, style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CurrencyText(
                type == TransactionType.subtract ? -txn.amount : txn.amount,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                showSign: true,
                colored: true,
              ),
              RelativeTime(txn.date),
            ],
          ),
        ],
      ),
    );
  }
}
