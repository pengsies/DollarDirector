import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/database_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('Account'),
          _AccountCard(),
          const SizedBox(height: 16),
          _SectionHeader('Appearance'),
          _AppearanceCard(),
          const SizedBox(height: 16),
          _SectionHeader('Preferences'),
          _PreferencesCard(),
          const SizedBox(height: 16),
          _SectionHeader('Categories'),
          _CategoriesCard(),
          const SizedBox(height: 16),
          _SectionHeader('Integrations'),
          _IntegrationsCard(),
          const SizedBox(height: 16),
          _SectionHeader('Data Management'),
          _DataManagementCard(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
    );
  }
}

class _AccountCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authNotifierProvider);
    return AppCard(
      child: authAsync.when(
        data: (user) => user != null ? _SignedIn(user: user) : _SignedOut(),
        loading: () => const CircularProgressIndicator(),
        error: (_, _) => _SignedOut(),
      ),
    );
  }
}

class _SignedIn extends ConsumerWidget {
  final Map<String, dynamic> user;
  const _SignedIn({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = user['email'] as String;
    final at = DateTime.tryParse(user['signedInAt'] as String? ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Signed in as $email', style: const TextStyle(color: AppColors.primary, fontSize: 14)),
        if (at != null) ...[
          const SizedBox(height: 4),
          Text(
            'Since ${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          child: const Text('Sign Out', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    );
  }
}

class _SignedOut extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        const Expanded(
          child: Text('Not signed in', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        ),
        TextButton(
          onPressed: () => _showSignInSheet(context, ref),
          child: const Text('Sign In'),
        ),
      ],
    );
  }

  void _showSignInSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => _SignInSheet(ref: ref),
    );
  }
}

class _SignInSheet extends StatefulWidget {
  final WidgetRef ref;
  const _SignInSheet({required this.ref});

  @override
  State<_SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<_SignInSheet> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sign In', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passCtrl,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading
                ? null
                : () async {
                    if (_emailCtrl.text.trim().isEmpty) return;
                    final nav = Navigator.of(context);
                    setState(() => _loading = true);
                    await widget.ref
                        .read(authNotifierProvider.notifier)
                        .signIn(_emailCtrl.text.trim());
                    if (!mounted) return;
                    nav.pop();
                  },
            child: _loading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLight = ref.watch(themeNotifierProvider).valueOrNull ?? false;
    return AppCard(
      child: Row(
        children: [
          const Expanded(child: Text('Light mode', style: TextStyle(fontSize: 14))),
          Switch(
            value: isLight,
            onChanged: (_) => ref.read(themeNotifierProvider.notifier).toggle(),
          ),
        ],
      ),
    );
  }
}

class _PreferencesCard extends ConsumerWidget {
  static const _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'SGD'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyNotifierProvider).valueOrNull ?? 'SGD';
    return AppCard(
      child: Row(
        children: [
          const Expanded(child: Text('Currency', style: TextStyle(fontSize: 14))),
          DropdownButton<String>(
            value: currency,
            dropdownColor: AppColors.surface,
            underline: const SizedBox.shrink(),
            items: _currencies
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) ref.read(currencyNotifierProvider.notifier).setCurrency(v);
            },
          ),
        ],
      ),
    );
  }
}

class _CategoriesCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesNotifierProvider);
    final ctrl = TextEditingController();
    return AppCard(
      child: catsAsync.when(
        data: (cats) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...cats.map((c) => Dismissible(
                  key: Key(c),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: AppColors.danger,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white, size: 18),
                  ),
                  onDismissed: (_) => ref.read(categoriesNotifierProvider.notifier).remove(c),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(c, style: const TextStyle(fontSize: 14)),
                  ),
                )),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(hintText: 'New category', isDense: true),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    final v = ctrl.text.trim();
                    if (v.isNotEmpty) {
                      ref.read(categoriesNotifierProvider.notifier).add(v);
                      ctrl.clear();
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ],
        ),
        loading: () => const CircularProgressIndicator(),
        error: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _IntegrationsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyAsync = ref.watch(avKeyNotifierProvider);
    final ctrl = TextEditingController(text: keyAsync.valueOrNull ?? '');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Alpha Vantage', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              keyAsync.when(
                data: (k) => Text(
                  k != null && k.isNotEmpty ? 'Active' : 'No API key',
                  style: TextStyle(
                    fontSize: 12,
                    color: k != null && k.isNotEmpty ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _DailyCountRow(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(hintText: 'Enter API key', isDense: true),
                  style: const TextStyle(fontSize: 16),
                  obscureText: true,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  final v = ctrl.text.trim();
                  if (v.isNotEmpty) {
                    ref.read(avKeyNotifierProvider.notifier).setKey(v);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('API key saved')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyCountRow extends StatefulWidget {
  @override
  State<_DailyCountRow> createState() => _DailyCountRowState();
}

class _DailyCountRowState extends State<_DailyCountRow> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();
    final storedDate = prefs.getString('dollar_director_av_count_date');
    final count = storedDate == today ? (prefs.getInt('dollar_director_av_daily_count') ?? 0) : 0;
    if (mounted) setState(() => _count = count);
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      'Estimated fetches today: $_count / 25',
      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
    );
  }
}

class _DataManagementCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _exportData(context, ref),
              child: const Text('Export Data'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: () => _confirmDelete(context, ref),
              child: const Text('Delete All Data'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(appDatabaseProvider);
      final assets = await db.assetsDao.getAll();
      final txns = await db.transactionsDao.getAll();
      final recurring = await db.recurringTransactionsDao.getAll();
      final prefs = await SharedPreferences.getInstance();

      final data = {
        'exportedAt': DateTime.now().toIso8601String(),
        'assets': assets.map((a) => {
          'id': a.id, 'name': a.name, 'type': a.type,
          'balance': a.balance, 'description': a.description,
          'tickerSymbol': a.tickerSymbol, 'createdAt': a.createdAt.toIso8601String(),
        }).toList(),
        'transactions': txns.map((t) => {
          'id': t.id, 'assetId': t.assetId, 'assetName': t.assetName,
          'type': t.type, 'amount': t.amount,
          'description': t.description, 'date': t.date.toIso8601String(),
        }).toList(),
        'recurring': recurring.map((r) => {
          'id': r.id, 'name': r.name, 'assetId': r.assetId,
          'type': r.type, 'amount': r.amount, 'frequency': r.frequency,
          'customDays': r.customDays, 'startDate': r.startDate.toIso8601String(),
          'isActive': r.isActive,
        }).toList(),
        'preferences': {
          'currency': prefs.getString('dollar_director_currency'),
          'theme': prefs.getString('dollar_director_theme'),
        },
      };

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/dollar_director_export.json');
      await file.writeAsString(jsonEncode(data));
      await Share.shareXFiles([XFile(file.path)], text: 'DollarDirector export');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete all data'),
        content: const Text('This will permanently delete all assets, transactions, and settings. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final db = ref.read(appDatabaseProvider);
              await db.deleteEverything();
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data deleted')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
