import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { system, light, dark }

class ThemeProvider extends ChangeNotifier {
  AppThemeMode _mode = AppThemeMode.system;
  static const String _themeKey = 'appThemeMode';

  ThemeProvider() {
    _loadThemeFromPrefs();
  }

  AppThemeMode get appThemeMode => _mode;

  // Converts to Flutter ThemeMode for MaterialApp
  ThemeMode get themeMode {
    switch (_mode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  // Legacy bool getter for backward compatibility
  bool get isDarkMode => _mode == AppThemeMode.dark;

  void setMode(AppThemeMode mode) {
    _mode = mode;
    _saveThemeToPrefs();
    notifyListeners();
  }

  // Legacy toggle for backward compatibility
  void toggleTheme() {
    _mode = _mode == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark;
    _saveThemeToPrefs();
    notifyListeners();
  }

  // Legacy bool setter for backward compatibility
  void setTheme(bool isDark) {
    _mode = isDark ? AppThemeMode.dark : AppThemeMode.light;
    _saveThemeToPrefs();
    notifyListeners();
  }

  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeKey);
    if (saved == 'light') {
      _mode = AppThemeMode.light;
    } else if (saved == 'dark') {
      _mode = AppThemeMode.dark;
    } else {
      // Default: follow system; fall back to light
      _mode = AppThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> _saveThemeToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    switch (_mode) {
      case AppThemeMode.system:
        await prefs.setString(_themeKey, 'system');
        break;
      case AppThemeMode.light:
        await prefs.setString(_themeKey, 'light');
        break;
      case AppThemeMode.dark:
        await prefs.setString(_themeKey, 'dark');
        break;
    }
  }
}
