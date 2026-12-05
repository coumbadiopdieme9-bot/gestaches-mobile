import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../l10n/app_localizations.dart';
import '../tasks/task_detail_screen.dart';
import '../tasks/add_task_screen.dart';
import '../calendar/calendar_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../auth/login_screen.dart';
import '../../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedPriority = 0;
  int selectedStatus = 0;

  final TextEditingController searchController =
  TextEditingController();

  String searchText = '';
  List<Map<String, dynamic>> tasks = [];
  bool isLoadingTasks = true;
  String username = '';

  // ============================================================
  // FILTRES
  // ============================================================

  List<Map<String, dynamic>> get filteredTasks {
    final query = searchText.trim().toLowerCase();

    return tasks.where((task) {
      final title =
      (task['title'] ?? '').toString().toLowerCase();

      final description =
      (task['description'] ?? '').toString().toLowerCase();

      final priority =
      (task['priority'] ?? 'Moyenne').toString();

      final completed = task['completed'] == true;

      // ----------------------------------------------------------
      // FILTRE PRIORITÉ
      // ----------------------------------------------------------

      final matchesPriority =
          selectedPriority == 0 ||
              (selectedPriority == 1 && priority == 'Haute') ||
              (selectedPriority == 2 && priority == 'Moyenne') ||
              (selectedPriority == 3 && priority == 'Basse');

      // ----------------------------------------------------------
      // FILTRE ÉTAT
      // ----------------------------------------------------------

      final matchesStatus =
          selectedStatus == 0 ||
              (selectedStatus == 1 && completed) ||
              (selectedStatus == 2 && !completed);

      // ----------------------------------------------------------
      // FILTRE RECHERCHE
      // ----------------------------------------------------------

      final matchesSearch =
          query.isEmpty ||
              title.contains(query) ||
              description.contains(query);

      return matchesPriority &&
          matchesSearch &&
          matchesStatus;
    }).toList();
  }

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    loadUsername();
    loadTasks();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // UTILISATEUR
  // ============================================================

  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      username = prefs.getString('username') ?? '';
    });
  }

  // ============================================================
  // CHARGER LES TÂCHES
  // ============================================================

  Future<void> loadTasks() async {
    try {
      final data = await ApiService.getTasks();

      if (!mounted) return;

      setState(() {
        tasks = data.map<Map<String, dynamic>>((task) {
          final priority =
              task['priority'] ?? 'Moyenne';

          Color priorityColor;

          if (priority == 'Haute') {
            priorityColor = Colors.red;
          } else if (priority == 'Basse') {
            priorityColor = Colors.green;
          } else {
            priorityColor = Colors.orange;
          }

          return {
            'id': task['id'],
            'documentId': task['documentId'],
            'title': task['title'] ?? '',
            'description': task['description'] ?? '',
            'date': task['date'] ?? '',
            'priority': priority,
            'color': priorityColor,
            'completed': task['completed'] == true,
          };
        }).toList();

        isLoadingTasks = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingTasks = false;
      });

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.loadTasksError(e.toString()),
          ),
        ),
      );
    }
  }

  // ============================================================
  // TERMINER / ROUVRIR UNE TÂCHE
  // ============================================================

  Future<void> toggleTaskCompleted(
      Map<String, dynamic> task,
      ) async {
    final newCompleted =
        task['completed'] != true;

    try {
      await ApiService.updateTask(
        documentId: task['documentId'],
        title: task['title'],
        description: task['description'],
        date: task['date'],
        priority: task['priority'],
        completed: newCompleted,
      );

      // ID stable de la notification
      final notificationId =
      task['documentId'].toString().hashCode.abs();

      if (newCompleted) {
        // Tâche terminée → supprimer son rappel
        await NotificationService.cancelTaskNotification(
          notificationId,
        );
      }

      if (!mounted) return;

      setState(() {
        task['completed'] = newCompleted;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
        ),
      );
    }
  }

  // ============================================================
  // TRADUCTION PRIORITÉS
  // ============================================================

  String localizedPriority(
      BuildContext context,
      String priority,
      ) {
    final l10n = AppLocalizations.of(context)!;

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

  // ============================================================
  // FORMAT DATE + HEURE
  // ============================================================

  String formatTaskDate(String rawDate) {
    if (rawDate.isEmpty) return '';

    try {
      final dateTime =
      DateTime.parse(rawDate).toLocal();

      final day =
      dateTime.day.toString().padLeft(2, '0');

      final month =
      dateTime.month.toString().padLeft(2, '0');

      final year =
      dateTime.year.toString();

      final hour =
      dateTime.hour.toString().padLeft(2, '0');

      final minute =
      dateTime.minute.toString().padLeft(2, '0');

      return '$day/$month/$year à $hour:$minute';
    } catch (_) {
      return rawDate;
    }
  }

  // ============================================================
  // DÉCONNEXION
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
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF9F7FF),

      // ========================================================
      // CORPS
      // ========================================================

      body: SafeArea(
        child: Column(
          children: [
            // ====================================================
            // HEADER
            // ====================================================

            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                20,
                8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeGreeting(
                            username.isNotEmpty
                                ? username
                                : l10n.homeUser,
                          ),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight:
                            FontWeight.w700,
                            color:
                            AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          l10n.homeSubtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color:
                            AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // NOTIFICATIONS
                  // ==================================================

                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const NotificationsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 23,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ====================================================
            // RECHERCHE
            // ====================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(12),
                        border: Border.all(
                          color:
                          const Color(0xFFE5E2ED),
                        ),
                      ),
                      child: TextField(
                        controller:
                        searchController,
                        onChanged: (value) {
                          setState(() {
                            searchText =
                                value.toLowerCase();
                          });
                        },
                        decoration:
                        InputDecoration(
                          hintText:
                          l10n.searchTask,
                          hintStyle:
                          const TextStyle(
                            fontSize: 13,
                            color:
                            AppColors
                                .textSecondary,
                          ),
                          prefixIcon:
                          const Icon(
                            Icons.search,
                            size: 21,
                            color:
                            AppColors
                                .textSecondary,
                          ),
                          suffixIcon:
                          searchText.isNotEmpty
                              ? IconButton(
                            icon:
                            const Icon(
                              Icons.clear,
                            ),
                            onPressed: () {
                              searchController
                                  .clear();

                              setState(() {
                                searchText =
                                '';
                              });
                            },
                          )
                              : null,
                          border:
                          InputBorder.none,
                          contentPadding:
                          const EdgeInsets
                              .symmetric(
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ==================================================
                  // FILTRE AVANCÉ
                  // ==================================================

                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(12),
                      border: Border.all(
                        color:
                        const Color(0xFFE5E2ED),
                      ),
                    ),
                    child: IconButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor:
                          Colors.transparent,
                          builder: (context) {
                            return Container(
                              padding:
                              const EdgeInsets.all(
                                20,
                              ),
                              decoration:
                              const BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                BorderRadius.vertical(
                                  top: Radius.circular(
                                    24,
                                  ),
                                ),
                              ),
                              child: Column(
                                mainAxisSize:
                                MainAxisSize.min,
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,
                                    children: [
                                      const Text(
                                        'Filtres avancés',
                                        style:
                                        TextStyle(
                                          fontSize: 20,
                                          fontWeight:
                                          FontWeight
                                              .bold,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          Navigator.pop(
                                            context,
                                          );
                                        },
                                        icon:
                                        const Icon(
                                          Icons.close,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                    height: 20,
                                  ),

                                  const Text(
                                    'État des tâches',
                                    style:
                                    TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                      FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 12,
                                  ),

                                  ListTile(
                                    leading:
                                    const Icon(
                                      Icons
                                          .list_alt_outlined,
                                    ),
                                    title: const Text(
                                      'Toutes les tâches',
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedStatus =
                                        0;
                                      });
                                      Navigator.pop(
                                        context,
                                      );
                                    },
                                  ),

                                  ListTile(
                                    leading:
                                    const Icon(
                                      Icons
                                          .check_circle_outline,
                                    ),
                                    title: const Text(
                                      'Tâches terminées',
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedStatus =
                                        1;
                                      });
                                      Navigator.pop(
                                        context,
                                      );
                                    },
                                  ),

                                  ListTile(
                                    leading:
                                    const Icon(
                                      Icons
                                          .radio_button_unchecked,
                                    ),
                                    title: const Text(
                                      'Tâches non terminées',
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedStatus =
                                        2;
                                      });
                                      Navigator.pop(
                                        context,
                                      );
                                    },
                                  ),

                                  const SizedBox(
                                    height: 10,
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      icon: const Icon(
                        Icons.tune,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ====================================================
            // FILTRES PRIORITÉ
            // ====================================================

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Row(
                children: [
                  _priorityFilter(
                    label: l10n.all,
                    index: 0,
                    color: AppColors.primary,
                  ),

                  const SizedBox(width: 8),

                  _priorityFilter(
                    label: l10n.high,
                    index: 1,
                    color: Colors.red,
                  ),

                  const SizedBox(width: 8),

                  _priorityFilter(
                    label: l10n.medium,
                    index: 2,
                    color: Colors.orange,
                  ),

                  const SizedBox(width: 8),

                  _priorityFilter(
                    label: l10n.low,
                    index: 3,
                    color: Colors.green,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ====================================================
            // LISTE DES TÂCHES
            // ====================================================

            Expanded(
              child: isLoadingTasks
                  ? const Center(
                child:
                CircularProgressIndicator(),
              )
                  : filteredTasks.isEmpty
                  ? Center(
                child: Text(
                  l10n.all,
                  style:
                  const TextStyle(
                    fontSize: 14,
                    color: AppColors
                        .textSecondary,
                  ),
                ),
              )
                  : ListView.builder(
                padding:
                const EdgeInsets
                    .fromLTRB(
                  20,
                  0,
                  20,
                  90,
                ),
                itemCount:
                filteredTasks.length,
                itemBuilder:
                    (context, index) {
                  final task =
                  filteredTasks[index];

                  return GestureDetector(
                    onTap: () async {
                      print(
                        'ID TÂCHE = ${task['id']}',
                      );

                      final updated =
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskDetailScreen(
                                documentId:
                                task[
                                'documentId'],
                                title:
                                task['title'],
                                description:
                                task[
                                'description'],
                                date:
                                task['date'],
                                priority:
                                task[
                                'priority'],
                                completed:
                                task['completed'] ==
                                    true,
                              ),
                        ),
                      );

                      if (updated == true) {
                        await loadTasks();
                      }
                    },
                    child: _taskCard(
                      title:
                      task['title'],
                      description:
                      task['description'],
                      date:
                      task['date'],
                      priority:
                      localizedPriority(
                        context,
                        task['priority'],
                      ),
                      color:
                      task['color'],
                      completed:
                      task['completed'] ==
                          true,
                      onCompletedChanged: () {
                        toggleTaskCompleted(
                          task,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ==========================================================
      // BOUTON +
      // ==========================================================

      floatingActionButton:
      FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
              const AddTaskScreen(),
            ),
          );

          if (!mounted) return;

          await loadTasks();
        },
        backgroundColor:
        AppColors.primary,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      // ==========================================================
      // NAVIGATION
      // ==========================================================

      bottomNavigationBar:
      BottomNavigationBar(
        currentIndex: 0,
        type:
        BottomNavigationBarType.fixed,
        selectedItemColor:
        AppColors.primary,
        unselectedItemColor:
        AppColors.textSecondary,
        backgroundColor:
        Colors.white,
        elevation: 8,
        selectedLabelStyle:
        const TextStyle(
          fontSize: 10,
          fontWeight:
          FontWeight.w600,
        ),
        unselectedLabelStyle:
        const TextStyle(
          fontSize: 10,
        ),
        onTap: (index) {
          if (index == 0) {
            return;
          }

          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const CalendarScreen(),
              ),
            );
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const NotificationsScreen(),
              ),
            );
          }

          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const ProfileScreen(),
              ),
            );
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(
              Icons.home_outlined,
            ),
            activeIcon: const Icon(
              Icons.home,
            ),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(
              Icons.calendar_month_outlined,
            ),
            activeIcon: const Icon(
              Icons.calendar_month,
            ),
            label: l10n.calendar,
          ),
          BottomNavigationBarItem(
            icon: const Icon(
              Icons.notifications_none,
            ),
            activeIcon: const Icon(
              Icons.notifications,
            ),
            label: l10n.notifications,
          ),
          BottomNavigationBarItem(
            icon: const Icon(
              Icons.person_outline,
            ),
            activeIcon: const Icon(
              Icons.person,
            ),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTRE PRIORITÉ
  // ============================================================

  Widget _priorityFilter({
    required String label,
    required int index,
    required Color color,
  }) {
    final bool selected =
        selectedPriority == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedPriority = index;
          });
        },
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: selected
                ? color.withOpacity(0.12)
                : Colors.white,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? color
                  : const Color(0xFFE5E2ED),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                FontWeight.w600,
                color: selected
                    ? color
                    : AppColors
                    .textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CARTE TÂCHE
  // ============================================================

  Widget _taskCard({
    required String title,
    required String description,
    required String date,
    required String priority,
    required Color color,
    required bool completed,
    required VoidCallback onCompletedChanged,
  }) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),
      padding:
      const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(14),
        border: Border.all(
          color:
          const Color(0xFFE8E5EF),
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(
              0.03,
            ),
            blurRadius: 8,
            offset:
            const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // ======================================================
          // CASE TERMINÉE
          // ======================================================

          GestureDetector(
            onTap: onCompletedChanged,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: completed
                    ? AppColors.primary
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(7),
                border: Border.all(
                  color: completed
                      ? AppColors.primary
                      : const Color(
                    0xFFD8D5E0,
                  ),
                  width: 1.5,
                ),
              ),
              child: completed
                  ? const Icon(
                Icons.check,
                size: 16,
                color: Colors.white,
              )
                  : null,
            ),
          ),

          const SizedBox(width: 10),

          // ======================================================
          // POINT DE PRIORITÉ
          // ======================================================

          Container(
            width: 9,
            height: 9,
            margin:
            const EdgeInsets.only(
              top: 7,
            ),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 11),

          // ======================================================
          // CONTENU
          // ======================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                  const TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w700,
                    color:
                    AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  maxLines: 2,
                  overflow:
                  TextOverflow.ellipsis,
                  style:
                  const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color:
                    AppColors
                        .textSecondary,
                  ),
                ),

                const SizedBox(height: 9),

                Row(
                  children: [
                    const Icon(
                      Icons
                          .calendar_today_outlined,
                      size: 13,
                      color:
                      AppColors
                          .textSecondary,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        formatTaskDate(
                          date,
                        ),
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          fontSize: 10,
                          color:
                          AppColors
                              .textSecondary,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // ==================================================
                    // PRIORITÉ
                    // ==================================================

                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        color.withOpacity(
                          0.10,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          8,
                        ),
                      ),
                      child: Text(
                        priority,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                          FontWeight.w600,
                          color: color,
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
}