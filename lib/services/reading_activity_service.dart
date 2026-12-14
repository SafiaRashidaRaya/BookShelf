import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Satu sumber data aktivitas membaca untuk streak, kalender, dan Wrapped.
class ReadingActivityService {
  static const _key = 'reading_days_v1';
  static String _dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static Future<List<String>> getDays() async {
    final prefs = await SharedPreferences.getInstance();
    final days = prefs.getStringList(_key) ?? <String>[];
    return days.toSet().toList()..sort();
  }

  static Future<void> recordToday() async {
    final prefs = await SharedPreferences.getInstance();
    final days = (prefs.getStringList(_key) ?? <String>[]).toSet();
    days.add(_dateKey(DateTime.now()));
    await prefs.setStringList(_key, days.toList()..sort());
  }
}
