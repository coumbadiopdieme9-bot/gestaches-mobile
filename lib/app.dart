import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'localization/material_localizations_delegate.dart';

class GestachesApp extends StatefulWidget {
const GestachesApp({super.key});

@override
State<GestachesApp> createState() => _GestachesAppState();
}

class _GestachesAppState extends State<GestachesApp> {
final ThemeProvider themeProvider = ThemeProvider();
final LocaleProvider localeProvider = LocaleProvider();

@override
void initState() {
super.initState();

themeProvider.addListener(_themeChanged);
localeProvider.addListener(_localeChanged);

_loadSettings();
}

Future<void> _loadSettings() async {
await themeProvider.loadTheme();
await localeProvider.loadLocale();

if (mounted) {
setState(() {});
}
}

void _themeChanged() {
if (mounted) {
setState(() {});
}
}

void _localeChanged() {
  print('========== MATERIAL APP ==========');
  print('NOUVELLE LANGUE = ${localeProvider.locale.languageCode}');
  print('==================================');

  if (mounted) {
    setState(() {});
  }
}

@override
void dispose() {
themeProvider.removeListener(_themeChanged);
themeProvider.dispose();

localeProvider.removeListener(_localeChanged);
localeProvider.dispose();

super.dispose();
}

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'Gestaches',

localizationsDelegates: const [
AppLocalizations.delegate,
AppMaterialLocalizationsDelegate(),
GlobalWidgetsLocalizations.delegate,
GlobalCupertinoLocalizations.delegate,
],

supportedLocales: AppLocalizations.supportedLocales,
locale: localeProvider.locale,

theme: AppTheme.lightTheme,
darkTheme: ThemeData.dark(),
themeMode: themeProvider.themeMode,

home: const SplashScreen(),
);
}
}