import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../providers/locale_provider.dart';
import '../../l10n/app_localizations.dart';

import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'language_screen.dart';
import 'theme_screen.dart';
import 'about_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = '';
  String email = '';
  String phone = '';

  bool isLoading = true;
  bool isUploadingPhoto = false;
  bool isDeletingAccount = false;

  String? profileImageUrl;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // ============================================================
  // CHARGEMENT DES INFORMATIONS DU PROFIL
  // ============================================================

  Future<void> loadUser() async {
    final savedUsername = await ApiService.getUsername();
    final savedEmail = await ApiService.getEmail();

    String? photoUrl;
    String? userPhone;

    try {
      photoUrl = await ApiService.getProfilePictureUrl();

      debugPrint('PHOTO PROFIL CHARGEE = $photoUrl');
    } catch (e) {
      debugPrint('ERREUR PHOTO PROFIL = $e');
    }

    try {
      userPhone = await ApiService.getUserPhone();
    } catch (e) {
      debugPrint('ERREUR TELEPHONE = $e');
    }

    if (!mounted) return;

    setState(() {
      username = savedUsername ?? '';
      email = savedEmail ?? '';
      phone = userPhone ?? '';
      profileImageUrl = photoUrl;
      isLoading = false;
    });
  }

  // ============================================================
  // OUVRIR UN ÉCRAN PUIS RECHARGER LE PROFIL AU RETOUR
  // ============================================================

  Future<void> openAndRefresh(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );

    if (!mounted) return;

    await loadUser();
  }

  // ============================================================
  // DECONNEXION
  // ============================================================

  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // ============================================================
  // PHOTO DE PROFIL
  // ============================================================

  Future<void> pickProfilePicture() async {
    try {
      final picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image == null) return;

      if (!mounted) return;

      setState(() {
        isUploadingPhoto = true;
      });

      final imageUrl = await ApiService.uploadProfilePicture(
        image.path,
      );

      if (!mounted) return;

      setState(() {
        profileImageUrl = imageUrl;
        isUploadingPhoto = false;
      });

      // Recharge immédiatement la photo depuis Strapi
      // afin d'avoir la vraie valeur enregistrée.
      await loadUser();

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profilePhotoUpdated),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploadingPhoto = false;
      });

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.error}: $e'),
        ),
      );
    }
  }

  // ============================================================
  // SUPPRESSION DU COMPTE
  // ============================================================

  Future<void> confirmDeleteAccount() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteAccountTitle),
          content: Text(l10n.deleteAccountMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                l10n.deleteAccount,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await deleteAccount();
  }

  Future<void> deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;

    if (!mounted) return;

    setState(() {
      isDeletingAccount = true;
    });

    try {
      await ApiService.deleteAccount();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.accountDeleted),
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 700),
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isDeletingAccount = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.deleteAccountError}: $e',
          ),
        ),
      );
    }
  }

  // ============================================================
  // LANGUE ACTUELLE
  // ============================================================

  String currentLanguage(BuildContext context) {
    final locale = LocaleProvider().locale;

    switch (locale.languageCode) {
      case 'wo':
        return 'Wolof';
      case 'en':
        return 'English';
      default:
        return 'Français';
    }
  }

  // ============================================================
  // CONSTRUCTION DE L'ECRAN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),
      body: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // BOUTON RETOUR
            // ====================================================

            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // ====================================================
            // EN-TÊTE PROFIL
            // ====================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 25,
                bottom: 25,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  // PHOTO DE PROFIL
                  GestureDetector(
                    onTap: isUploadingPhoto
                        ? null
                        : pickProfilePicture,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: Colors.white,
                          backgroundImage:
                          profileImageUrl != null &&
                              profileImageUrl!.isNotEmpty
                              ? NetworkImage(
                            profileImageUrl!.startsWith('http')
                                ? profileImageUrl!
                                : '${ApiService.baseUrl}$profileImageUrl',
                          )
                              : null,
                          child:
                          profileImageUrl == null ||
                              profileImageUrl!.isEmpty
                              ? const Icon(
                            Icons.person,
                            size: 50,
                            color: AppColors.primary,
                          )
                              : null,
                        ),

                        // BOUTON CAMERA
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          child: isUploadingPhoto
                              ? const Padding(
                            padding: EdgeInsets.all(6),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // NOM
                  Text(
                    isLoading ? l10n.loading : username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // EMAIL
                  Text(
                    email,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),

                  // TELEPHONE
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      phone,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 15),

            // ====================================================
            // OPTIONS
            // ====================================================

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                children: [
                  // ------------------------------------------------
                  // MODIFIER LE PROFIL
                  // ------------------------------------------------

                  _ProfileOption(
                    icon: Icons.person_outline,
                    title: l10n.editProfile,
                    onTap: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(
                            username: username,
                            email: email,
                            phone: phone,
                          ),
                        ),
                      );

                      if (updated == true && mounted) {
                        await loadUser();
                      } else if (mounted) {
                        // Même si aucune modification n'a été faite,
                        // on recharge le profil.
                        await loadUser();
                      }
                    },
                  ),

                  // ------------------------------------------------
                  // CHANGER LE MOT DE PASSE
                  // ------------------------------------------------

                  _ProfileOption(
                    icon: Icons.lock_outline,
                    title: l10n.changePassword,
                    onTap: () {
                      openAndRefresh(
                        const ChangePasswordScreen(),
                      );
                    },
                  ),

                  // ------------------------------------------------
                  // LANGUE
                  // ------------------------------------------------

                  _ProfileOption(
                    icon: Icons.language,
                    title: l10n.language,
                    trailing: currentLanguage(context),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LanguageScreen(
                            currentLocale:
                            LocaleProvider().locale,
                            onLanguageChanged:
                                (locale) async {
                              await LocaleProvider()
                                  .setLocale(locale);

                              if (mounted) {
                                setState(() {});
                              }
                            },
                          ),
                        ),
                      );

                      if (mounted) {
                        setState(() {});
                        await loadUser();
                      }
                    },
                  ),

                  // ------------------------------------------------
                  // THÈME
                  // ------------------------------------------------

                  _ProfileOption(
                    icon: Icons.dark_mode_outlined,
                    title: l10n.theme,
                    trailing: l10n.light,
                    onTap: () {
                      openAndRefresh(
                        const ThemeScreen(),
                      );
                    },
                  ),

                  // ------------------------------------------------
                  // À PROPOS
                  // ------------------------------------------------

                  _ProfileOption(
                    icon: Icons.info_outline,
                    title: l10n.about,
                    onTap: () {
                      openAndRefresh(
                        const AboutScreen(),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // =================================================
                  // SUPPRIMER LE COMPTE
                  // =================================================

                  TextButton.icon(
                    onPressed:
                    isLoading || isDeletingAccount
                        ? null
                        : confirmDeleteAccount,
                    icon: isDeletingAccount
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.red,
                      ),
                    )
                        : const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    label: Text(
                      isDeletingAccount
                          ? l10n.deletingAccount
                          : l10n.deleteAccount,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // =================================================
                  // DÉCONNEXION
                  // =================================================

                  TextButton.icon(
                    onPressed:
                    isLoading || isDeletingAccount
                        ? null
                        : logout,
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.red,
                    ),
                    label: Text(
                      l10n.logout,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// OPTION DU PROFIL
// ================================================================

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            leading: Icon(
              icon,
              color: AppColors.textPrimary,
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailing != null)
                  Text(
                    trailing!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}