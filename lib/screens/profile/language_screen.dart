import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/locale_provider.dart';

class LanguageScreen extends StatefulWidget {
final Locale currentLocale;
final Function(Locale) onLanguageChanged;

const LanguageScreen({
super.key,
required this.currentLocale,
required this.onLanguageChanged,
});

@override
State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
late String selectedLanguage;

final Map<String, Locale> languages = {
'Français': const Locale('fr'),
'Wolof': const Locale('wo'),
'English': const Locale('en'),
};

@override
void initState() {
super.initState();

switch (widget.currentLocale.languageCode) {
case 'wo':
selectedLanguage = 'Wolof';
break;
case 'en':
selectedLanguage = 'English';
break;
default:
selectedLanguage = 'Français';
}
}

Future<void> saveLanguage(String language) async {
final prefs = await SharedPreferences.getInstance();

String languageCode;

switch (language) {
case 'Wolof':
languageCode = 'wo';
break;
case 'English':
languageCode = 'en';
break;
default:
languageCode = 'fr';
}

await prefs.setString('language', languageCode);
}

Future<void> selectLanguage(String language) async {
  setState(() {
    selectedLanguage = language;
  });

  final locale = languages[language]!;

  print('========== LANGUE CLIQUEE ==========');
  print('Langue : $language');
  print('Code : ${locale.languageCode}');
  print('====================================');

  await LocaleProvider().setLocale(locale);

  widget.onLanguageChanged(locale);

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Langue sélectionnée : $language',
      ),
    ),
  );
}


@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF9F7FF),
appBar: AppBar(
backgroundColor: AppColors.primary,
foregroundColor: Colors.white,
elevation: 0,
title: const Text(
'Langue',
style: TextStyle(
fontWeight: FontWeight.w700,
),
),
),
body: ListView.builder(
padding: const EdgeInsets.all(20),
itemCount: languages.length,
itemBuilder: (context, index) {
final language = languages.keys.elementAt(index);

return Container(
margin: const EdgeInsets.only(bottom: 10),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(12),
),
child: ListTile(
title: Text(
language,
style: const TextStyle(
fontSize: 15,
fontWeight: FontWeight.w500,
color: AppColors.textPrimary,
),
),
trailing: selectedLanguage == language
? const Icon(
Icons.check_circle,
color: AppColors.primary,
)
    : const Icon(
Icons.radio_button_unchecked,
color: AppColors.textSecondary,
),
onTap: () => selectLanguage(language),
),
);
},
),
);
}
}