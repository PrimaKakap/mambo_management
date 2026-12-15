// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import '../data/database/database_helper.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadThemeFromDatabase();
  }

  Future<void> _loadThemeFromDatabase() async {
    try {
      final settings = await DatabaseHelper.instance.getAppSettings();
      final isDark = (settings['is_dark_mode'] as int? ?? 0) == 1;
      final loadedMode = isDark ? ThemeMode.dark : ThemeMode.light;
      if (_themeMode != loadedMode) {
        _themeMode = loadedMode;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setDarkMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      await DatabaseHelper.instance.updateAppSettings({
        'is_dark_mode': isDark ? 1 : 0,
      });
    } catch (_) {}
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!isDarkMode);
  }
}