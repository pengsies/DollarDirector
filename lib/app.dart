import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/providers/accent_color_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/assets/assets_screen.dart';
import 'features/assets/asset_detail_screen.dart';
import 'features/transactions/transactions_screen.dart';
import 'features/budgets/budgets_screen.dart';
import 'features/budgets/budget_form_screen.dart';
import 'features/recurring/recurring_list_screen.dart';
import 'features/recurring/recurring_form_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/settings/settings_screen.dart';
import 'shared/widgets/app_shell.dart';

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
        GoRoute(path: '/assets', builder: (_, _) => const AssetsScreen()),
        GoRoute(
          path: '/assets/:id',
          builder: (_, state) => AssetDetailScreen(id: state.pathParameters['id']!),
        ),
        GoRoute(path: '/transactions', builder: (_, _) => const TransactionsScreen()),
        GoRoute(path: '/budgets', builder: (_, _) => const BudgetsScreen()),
        GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    ),
    GoRoute(path: '/budgets/add', builder: (_, _) => const BudgetFormScreen()),
    GoRoute(
      path: '/budgets/edit/:id',
      builder: (_, state) => BudgetFormScreen(editId: state.pathParameters['id']),
    ),
    GoRoute(path: '/recurring', builder: (_, _) => const RecurringListScreen()),
    GoRoute(path: '/recurring/add', builder: (_, _) => const RecurringFormScreen()),
    GoRoute(
      path: '/recurring/edit/:id',
      builder: (_, state) => RecurringFormScreen(editId: state.pathParameters['id']),
    ),
  ],
);

class DollarDirectorApp extends ConsumerWidget {
  const DollarDirectorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLight = ref.watch(themeNotifierProvider).valueOrNull ?? false;
    final accent = ref.watch(accentColorProvider);
    return MaterialApp.router(
      title: 'DollarDirector',
      theme: isLight ? buildLightTheme(primary: accent) : buildDarkTheme(primary: accent),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
