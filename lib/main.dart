import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/reading_reminder_service.dart';
import 'database/database_helper.dart';
import 'providers/book_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/book_repository.dart';
import 'services/statistics_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await ReadingReminderService.instance.initialize();

  final themeProvider = ThemeProvider();
  await themeProvider.load();

  final repository = BookRepository(DatabaseHelper.instance);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<BookProvider>(
          create: (_) =>
              BookProvider(repository, StatisticsService(repository))..init(),
        ),
      ],
      child: const BookShelfApp(),
    ),
  );
}
