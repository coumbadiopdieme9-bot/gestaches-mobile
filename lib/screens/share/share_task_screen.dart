import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:android_intent_plus/android_intent.dart';

import '../../core/theme/app_colors.dart';

class ShareTaskScreen extends StatelessWidget {
  final String title;
  final String description;
  final String date;
  final String priority;

  const ShareTaskScreen({
    super.key,
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
  });

  // ============================================================
  // CONTENU À PARTAGER
  // ============================================================

  String get shareText {
    return '''
📋 Tâche : $title

📝 Description : $description

📅 Date : $date

⭐ Priorité : $priority

Partagée depuis Gestaches.
''';
  }

  // ============================================================
  // PARTAGER
  // ============================================================

  Future<void> shareTask(
      BuildContext context, {
        String? packageName,
      }) async {
    try {
      // Si aucun package n'est fourni,
      // on ouvre le partage Android classique.
      if (packageName == null) {
        await SharePlus.instance.share(
          ShareParams(
            text: shareText,
            subject: 'Tâche Gestaches : $title',
          ),
        );
        return;
      }

      final intent = AndroidIntent(
        action: 'android.intent.action.SEND',
        type: 'text/plain',
        package: packageName,
        arguments: {
          'android.intent.extra.TEXT': shareText,
          'android.intent.extra.SUBJECT':
          'Tâche Gestaches : $title',
        },
      );

      await intent.launch();
    } catch (e) {
      if (!context.mounted) return;

      // Si l'application n'est pas installée,
      // on revient au partage Android général.
      try {
        await SharePlus.instance.share(
          ShareParams(
            text: shareText,
            subject: 'Tâche Gestaches : $title',
          ),
        );
      } catch (_) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Impossible de partager la tâche.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F7FF),
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),

        title: const Text(
          'Partager la tâche',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // ====================================================
            // CARTE DE LA TÂCHE
            // ====================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    description.isEmpty
                        ? 'Aucune description'
                        : description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    priority,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Partager sur',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 18),

            // ====================================================
            // RÉSEAUX SOCIAUX
            // ====================================================

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              crossAxisCount: 3,

              mainAxisSpacing: 14,
              crossAxisSpacing: 14,

              childAspectRatio: 1,

              children: [

                _ShareButton(
                  icon: FontAwesomeIcons.whatsapp,
                  label: 'WhatsApp',
                  onPressed: () => shareTask(
                    context,
                    packageName: 'com.whatsapp',
                  ),
                ),

                _ShareButton(
                  icon: FontAwesomeIcons.facebook,
                  label: 'Facebook',
                  onPressed: () => shareTask(
                    context,
                    packageName: 'com.facebook.katana',
                  ),
                ),

                _ShareButton(
                  icon: FontAwesomeIcons.xTwitter,
                  label: 'X',
                  onPressed: () => shareTask(
                    context,
                    packageName: 'com.twitter.android',
                  ),
                ),

                _ShareButton(
                  icon: FontAwesomeIcons.instagram,
                  label: 'Instagram',
                  onPressed: () => shareTask(
                    context,
                    packageName: 'com.instagram.android',
                  ),
                ),

                _ShareButton(
                  icon: FontAwesomeIcons.linkedin,
                  label: 'LinkedIn',
                  onPressed: () => shareTask(
                    context,
                    packageName: 'com.linkedin.android',
                  ),
                ),

                _ShareButton(
                  icon: FontAwesomeIcons.shareNodes,
                  label: 'Autre',
                  onPressed: () => shareTask(context),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ====================================================
            // BOUTON ANNULER
            // ====================================================

            SizedBox(
              width: double.infinity,
              height: 50,

              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,

                  side: const BorderSide(
                    color: AppColors.primary,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                child: const Text(
                  'Annuler',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// BOUTON DE PARTAGE
// ================================================================

class _ShareButton extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ShareButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,

      borderRadius: BorderRadius.circular(12),

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: const Color(0xFFE2E0E8),
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            FaIcon(
              icon,
              size: 30,
              color: AppColors.primary,
            ),

            const SizedBox(height: 8),

            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}