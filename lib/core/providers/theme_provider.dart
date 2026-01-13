import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferences sharedPreferences;
  static const String _themeKey = 'theme_mode';

  ThemeProvider({required this.sharedPreferences}) {
    _loadTheme();
  }

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void _loadTheme() {
    final String? themeString = sharedPreferences.getString(_themeKey);
    if (themeString != null) {
      if (themeString == 'light') {
        _themeMode = ThemeMode.light;
      } else if (themeString == 'dark') {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.system;
      }
      notifyListeners();
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    await sharedPreferences.setString(
      _themeKey,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
    notifyListeners();
  }

  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      // Default to dark mode if system is not available or check logic?
      // Actually usually system means we don't know yet until context,
      // but for toggle switch state, we need a concrete value.
      // Let's default to dark as per original design or system brightness if possible (but tricky without context).
      // For simplicity in this app context which started dark, let's treat system as dark or check logical equivalent.
      // However, usually SchedulerBinding.instance.window.platformBrightness can tell us, but that's a bit low level.
      // Let's just return true if dark/system (assuming dark default) or strictly check mode.
      return _themeMode == ThemeMode.dark;
    }
    return _themeMode == ThemeMode.dark;
  }
}
