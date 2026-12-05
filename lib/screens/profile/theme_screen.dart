import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/theme_provider.dart';

class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  String selectedTheme = 'Clair';

  final ThemeProvider themeProvider = ThemeProvider();

  final List<String> themes = [
    'Clair',
    'Sombre',
    'Système',
  ];

  IconData getThemeIcon(String theme) {
    switch (theme) {
      case 'Clair':
        return Icons.light_mode_outlined;
      case 'Sombre':
        return Icons.dark_mode_outlined;
      default:
        return Icons.settings_brightness_outlined;
    }
  }

  @override
  void initState() {
    super.initState();
    loadSelectedTheme();
  }

  Future<void> loadSelectedTheme() async {
    await themeProvider.loadTheme();

    if (!mounted) return;

    setState(() {
      switch (themeProvider.themeMode) {
        case ThemeMode.dark:
          selectedTheme = 'Sombre';
          break;

        case ThemeMode.system:
          selectedTheme = 'Système';
          break;

        default:
          selectedTheme = 'Clair';
      }
    });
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
          'Thème',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: themes.length,
        itemBuilder: (context, index) {
          final theme = themes[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Icon(
                getThemeIcon(theme),
                color: AppColors.primary,
              ),
              title: Text(
                theme,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: selectedTheme == theme
                  ? const Icon(
                Icons.check_circle,
                color: AppColors.primary,
              )
                  : const Icon(
                Icons.radio_button_unchecked,
                color: AppColors.textSecondary,
              ),
              onTap: () async {
                setState(() {
                  selectedTheme = theme;
                });

                await themeProvider.setTheme(theme);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Thème sélectionné : $theme',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}