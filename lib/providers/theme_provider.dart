import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Menyimpan preferensi tema (dark mode) dan nama pengguna.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  String _userName = AppConstants.defaultUserName;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;
  String get userName => _userName;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = prefs.getString(AppConstants.prefThemeMode) == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    _userName =
        prefs.getString(AppConstants.prefUserName) ??
        AppConstants.defaultUserName;
    notifyListeners();
  }

  Future<void> toggleDark() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefThemeMode,
      isDark ? 'dark' : 'light',
    );
  }

  Future<void> setUserName(String name) async {
    final clean = name.trim();
    _userName = clean.isEmpty ? AppConstants.defaultUserName : clean;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefUserName, _userName);
  }
}
