import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static final LocaleProvider _instance = LocaleProvider._internal();

  factory LocaleProvider() {
    return _instance;
  }

  LocaleProvider._internal();

  Locale _locale = const Locale('fr');

  Locale get locale => _locale;

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('language');

    switch (savedLanguage) {
      case 'wo':
        _locale = const Locale('wo');
        break;
      case 'en':
        _locale = const Locale('en');
        break;
      default:
        _locale = const Locale('fr');
    }

    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', locale.languageCode);

    notifyListeners();
  }
}