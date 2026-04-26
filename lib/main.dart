import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/providers/database_provider.dart';
import 'core/services/recurring_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  final db = container.read(appDatabaseProvider);
  await RecurringService(db).checkAndExecute();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const DollarDirectorApp(),
    ),
  );
}
