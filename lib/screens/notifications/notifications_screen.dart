import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> tasks = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // ======================================================
  // CHARGER LES TÂCHES
  // ======================================================

  Future<void> loadNotifications() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getTasks();

      if (!mounted) return;

      setState(() {
        tasks = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
        isLoading = false;
      });
    }
  }

  // ======================================================
  // TÂCHES COMPLÉTÉES
  // ======================================================

  List<Map<String, dynamic>> get completedTasks {
    return tasks.where((task) {
      return task['completed'] == true;
    }).toList();
  }

  // ======================================================
  // TÂCHES À VENIR
  // ======================================================

  List<Map<String, dynamic>> get upcomingTasks {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    return tasks.where((task) {
      if (task['completed'] == true) {
        return false;
      }

      final dateString = task['date']?.toString() ?? '';

      if (dateString.isEmpty) {
        return false;
      }

      final date = DateTime.tryParse(dateString);

      if (date == null) {
        return false;
      }

      final taskDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      return !taskDate.isBefore(today);
    }).toList();
  }

  // ======================================================
  // RAPPELS
  // ======================================================

  List<Map<String, dynamic>> get reminderTasks {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    final limit = today.add(
      const Duration(days: 2),
    );

    return tasks.where((task) {
      if (task['completed'] == true) {
        return false;
      }

      final dateString = task['date']?.toString() ?? '';

      if (dateString.isEmpty) {
        return false;
      }

      final date = DateTime.tryParse(dateString);

      if (date == null) {
        return false;
      }

      final taskDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      return !taskDate.isBefore(today) &&
          !taskDate.isAfter(limit);
    }).toList();
  }

  // ======================================================
  // OUVRIR UNE CATÉGORIE
  // ======================================================

  void openNotificationList({
    required String title,
    required String message,
    required IconData icon,
    required List<Map<String, dynamic>> notificationTasks,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationTasksScreen(
          title: title,
          message: message,
          icon: icon,
          tasks: notificationTasks,
        ),
      ),
    );
  }

  // ======================================================
  // BUILD
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),

      // ====================================================
      // APP BAR
      // ====================================================

      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F7FF),
        elevation: 0,

        title: Text(
          l10n.notifications,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ====================================================
      // CORPS
      // ====================================================

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : errorMessage != null
          ? _buildError()
          : RefreshIndicator(
        color: AppColors.primary,

        onRefresh: loadNotifications,

        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [
            // ==================================================
            // TÂCHE À VENIR
            // ==================================================

            _NotificationCard(
              icon: Icons.alarm,

              title: l10n.upcomingTask,

              message: upcomingTasks.isEmpty
                  ? l10n.noUpcomingTask
                  : l10n.upcomingTasksCount(
                upcomingTasks.length,
              ),

              time: l10n.viewTasks,

              onTap: () {
                openNotificationList(
                  title: l10n.upcomingTasks,
                  message:
                  l10n.upcomingTasksMessage,
                  icon: Icons.alarm,
                  notificationTasks:
                  upcomingTasks,
                );
              },
            ),

            const SizedBox(height: 12),

            // ==================================================
            // TÂCHE COMPLÉTÉE
            // ==================================================

            _NotificationCard(
              icon: Icons.check_circle_outline,

              title: l10n.completedTask,

              message: completedTasks.isEmpty
                  ? l10n.noCompletedTask
                  : l10n.completedTasksCount(
                completedTasks.length,
              ),

              time: l10n.viewTasks,

              onTap: () {
                openNotificationList(
                  title: l10n.completedTasks,
                  message:
                  l10n.completedTasksMessage,
                  icon:
                  Icons.check_circle_outline,
                  notificationTasks:
                  completedTasks,
                );
              },
            ),

            const SizedBox(height: 12),

            // ==================================================
            // RAPPEL
            // ==================================================

            _NotificationCard(
              icon:
              Icons.notifications_none,

              title: l10n.reminder,

              message: reminderTasks.isEmpty
                  ? l10n.noReminder
                  : l10n.remindersCount(
                reminderTasks.length,
              ),

              time: l10n.viewTasks,

              onTap: () {
                openNotificationList(
                  title: l10n.reminders,
                  message:
                  l10n.remindersMessage,
                  icon:
                  Icons.notifications_none,
                  notificationTasks:
                  reminderTasks,
                );
              },
            ),

            // ==================================================
// NOTIFICATION DE TEST
// ==================================================

          Center(
            child: ElevatedButton.icon(
              onPressed: () async {
                final notificationTime = DateTime.now().add(
                  const Duration(seconds: 30),
                );

                await NotificationService.scheduleTaskNotification(
                  notificationId: 999,
                  taskTitle: 'Test 30 secondes',
                  scheduledDate: notificationTime,
                );

                await NotificationService.checkScheduledNotifications();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Notification programmée dans 30 secondes.',
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.schedule,
              ),
              label: const Text(
                'Programmer un test dans 30 secondes',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ),

            const SizedBox(height: 20),

            // ==================================================
            // TOTAL
            // ==================================================

            Center(
              child: Text(
                l10n.totalTasks(tasks.length),

                style: const TextStyle(
                  fontSize: 12,
                  color:
                  AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // ERREUR
  // ======================================================

  Widget _buildError() {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            const Icon(
              Icons.error_outline,
              size: 50,
              color: AppColors.primary,
            ),

            const SizedBox(height: 15),

            Text(
              l10n.notificationsLoadError,

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              errorMessage ?? '',

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loadNotifications,

              style: ElevatedButton.styleFrom(
                backgroundColor:
                AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),

              child: Text(
                l10n.retry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// CARTE NOTIFICATION
// ======================================================

class _NotificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String time;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(14),

      child: InkWell(
        onTap: onTap,

        borderRadius:
        BorderRadius.circular(14),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              // ==================================================
              // ICÔNE
              // ==================================================

              Container(
                width: 42,
                height: 42,

                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withValues(alpha: 0.10),

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                child: Icon(
                  icon,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 12),

              // ==================================================
              // TEXTE
              // ==================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w700,
                        color:
                        AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      message,

                      style: const TextStyle(
                        fontSize: 12,
                        color:
                        AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      time,

                      style: const TextStyle(
                        fontSize: 10,
                        color:
                        AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Padding(
                padding:
                EdgeInsets.only(top: 12),

                child: Icon(
                  Icons.chevron_right,

                  color:
                  AppColors.textSecondary,

                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// LISTE DES TÂCHES D'UNE NOTIFICATION
// ======================================================

class NotificationTasksScreen
    extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final List<Map<String, dynamic>> tasks;

  const NotificationTasksScreen({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final l10n =
    AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF9F7FF),

      // ==================================================
      // APP BAR
      // ==================================================

      appBar: AppBar(
        backgroundColor:
        const Color(0xFFF9F7FF),

        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },

          icon: const Icon(
            Icons.arrow_back,
            color:
            AppColors.textPrimary,
          ),
        ),

        title: Text(
          title,

          style: const TextStyle(
            color:
            AppColors.textPrimary,
            fontSize: 19,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ),

      // ==================================================
      // CORPS
      // ==================================================

      body: tasks.isEmpty
          ? _buildEmpty(context)
          : ListView(
        padding:
        const EdgeInsets.all(20),

        children: [
          // ==========================================
          // EN-TÊTE
          // ==========================================

          Container(
            padding:
            const EdgeInsets.all(16),

            decoration:
            BoxDecoration(
              color: Colors.white,

              borderRadius:
              BorderRadius.circular(14),
            ),

            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,

                  decoration:
                  BoxDecoration(
                    color: AppColors
                        .primary
                        .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                    BorderRadius
                        .circular(13),
                  ),

                  child: Icon(
                    icon,
                    color:
                    AppColors.primary,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    message,

                    style:
                    const TextStyle(
                      fontSize: 13,
                      color: AppColors
                          .textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ==========================================
          // TÂCHES
          // ==========================================

          ...tasks.map(
                (task) =>
                _TaskNotificationItem(
                  task: task,
                ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // AUCUNE TÂCHE
  // ======================================================

  Widget _buildEmpty(BuildContext context) {
    final l10n =
    AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 55,
              color: AppColors.primary,
            ),

            const SizedBox(height: 18),

            Text(
              l10n.noTasks,

              style: const TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.w700,
                color:
                AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.noNotificationsCategory,

              textAlign:
              TextAlign.center,

              style: const TextStyle(
                fontSize: 13,
                color:
                AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// UNE TÂCHE
// ======================================================

class _TaskNotificationItem
    extends StatelessWidget {
  final Map<String, dynamic> task;

  const _TaskNotificationItem({
    required this.task,
  });

  // ======================================================
  // FORMAT DATE
  // ======================================================

  String _formatDate(
      BuildContext context,
      String? dateString,
      ) {
    final l10n =
    AppLocalizations.of(context)!;

    if (dateString == null ||
        dateString.isEmpty) {
      return l10n.dateNotDefined;
    }

    final date =
    DateTime.tryParse(dateString);

    if (date == null) {
      return dateString;
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n =
    AppLocalizations.of(context)!;

    final title =
        task['title']?.toString() ??
            l10n.untitled;

    final description =
        task['description']?.toString() ??
            '';

    final date =
        task['date']?.toString() ?? '';

    final priority =
        task['priority']?.toString() ??
            'Moyenne';

    final completed =
        task['completed'] == true;

    return Container(
      margin:
      const EdgeInsets.only(bottom: 12),

      padding:
      const EdgeInsets.all(16),

      decoration:
      BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          // ==================================================
          // ICÔNE
          // ==================================================

          Container(
            width: 42,
            height: 42,

            decoration:
            BoxDecoration(
              color: completed
                  ? Colors.green
                  .withValues(alpha: 0.10)
                  : AppColors.primary
                  .withValues(alpha: 0.10),

              borderRadius:
              BorderRadius.circular(12),
            ),

            child: Icon(
              completed
                  ? Icons.check_circle
                  : Icons.task_alt,

              color: completed
                  ? Colors.green
                  : AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),

          // ==================================================
          // CONTENU
          // ==================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w700,
                    color:
                    AppColors.textPrimary,
                  ),
                ),

                if (description.isNotEmpty) ...[
                  const SizedBox(height: 5),

                  Text(
                    description,

                    maxLines: 2,

                    overflow:
                    TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 12,
                      color:
                      AppColors.textSecondary,
                    ),
                  ),
                ],

                const SizedBox(height: 9),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color:
                      AppColors.textSecondary,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      _formatDate(
                        context,
                        date,
                      ),

                      style:
                      const TextStyle(
                        fontSize: 11,
                        color:
                        AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Text(
                      _localizedPriority(
                        context,
                        priority,
                      ),

                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                        FontWeight.w600,
                        color:
                        _priorityColor(
                          priority,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // PRIORITÉ TRADUITE
  // ======================================================

  String _localizedPriority(
      BuildContext context,
      String priority,
      ) {
    final l10n =
    AppLocalizations.of(context)!;

    switch (priority) {
      case 'Haute':
        return l10n.high;

      case 'Moyenne':
        return l10n.medium;

      case 'Basse':
        return l10n.low;

      default:
        return priority;
    }
  }

  // ======================================================
  // COULEUR PRIORITÉ
  // ======================================================

  Color _priorityColor(
      String priority,
      ) {
    switch (priority) {
      case 'Haute':
        return Colors.red;

      case 'Basse':
        return Colors.green;

      default:
        return Colors.orange;
    }
  }
}