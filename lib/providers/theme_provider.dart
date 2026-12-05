import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString('theme_mode');

    switch (savedTheme) {
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;

      case 'system':
        _themeMode = ThemeMode.system;
        break;

      default:
        _themeMode = ThemeMode.light;
    }

    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();

    switch (theme) {
      case 'Sombre':
        _themeMode = ThemeMode.dark;
        await prefs.setString('theme_mode', 'dark');
        break;

      case 'Système':
        _themeMode = ThemeMode.system;
        await prefs.setString('theme_mode', 'system');
        break;

      default:
        _themeMode = ThemeMode.light;
        await prefs.setString('theme_mode', 'light');
    }

    notifyListeners();
  }
}