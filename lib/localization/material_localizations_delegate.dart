import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const AppMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return true;
  }

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    // Flutter ne possède pas de MaterialLocalizations en wolof.
    // On utilise les textes français pour les composants Material.
    if (locale.languageCode == 'wo') {
      return GlobalMaterialLocalizations.delegate.load(
        const Locale('fr'),
      );
    }

    return GlobalMaterialLocalizations.delegate.load(locale);
  }

  @override
  bool shouldReload(AppMaterialLocalizationsDelegate old) {
    return false;
  }
}