import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'light_theme.dart';
import 'dark_theme.dart';
class RydyColors {
  static const Color darkBg = Color(0xFF181818);
  static const Color cardBg = Color(0xFF232323);
  static const Color textColor = Colors.white;
  static const Color subText = Colors.white70;
}
class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  bool _isDarkMode = false;
  ThemeProvider() {
    _loadTheme();
  }
  bool get isDarkMode => _isDarkMode;
  ThemeData get theme => _isDarkMode ? getDarkTheme() : getLightTheme();
  dynamic get colors => _isDarkMode ? DarkThemeColors : LightThemeColors;
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveTheme();
    notifyListeners();
  }
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners();
  }
  Future<void> _saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }
} 