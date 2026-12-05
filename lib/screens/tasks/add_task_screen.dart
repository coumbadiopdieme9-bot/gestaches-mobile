import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String selectedPriority = 'Moyenne';

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ============================================================
  // DATE
  // ============================================================

  Future<void> selectDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(
        now.year,
        now.month,
        now.day,
      ),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // ============================================================
  // HEURE
  // ============================================================

  Future<void> selectTime() async {
    final now = TimeOfDay.now();

    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? now,
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  // ============================================================
  // AJOUTER LA TÂCHE
  // ============================================================

  Future<void> addTask() async {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir un titre.',
          ),
        ),
      );
      return;
    }

    try {
      String? date;

      // Si une date est choisie
      if (selectedDate != null) {
        final dateValue = selectedDate!;

        // Si aucune heure n'est choisie,
        // on utilise 00:00
        final hour = selectedTime?.hour ?? 0;
        final minute = selectedTime?.minute ?? 0;

        debugPrint('HEURE CHOISIE = ${selectedTime?.hour}:${selectedTime?.minute}');
        debugPrint('HEURE ENVOYÉE = $hour:$minute');

        final finalDateTime = DateTime(
          dateValue.year,
          dateValue.month,
          dateValue.day,
          hour,
          minute,
        );

        // Format ISO pour Strapi
        date = finalDateTime.toIso8601String();
      }

      debugPrint('========== TEST HEURE ==========');
      debugPrint('selectedTime = $selectedTime');
      debugPrint('heure = ${selectedTime?.hour}');
      debugPrint('minute = ${selectedTime?.minute}');
      debugPrint('date envoyée = $date');
      debugPrint('================================');

      final createdTask = await ApiService.createTask(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        date: date,
        priority: selectedPriority,
      );

// ============================================================
// NOTIFICATION DE LA TÂCHE
// ============================================================

      if (selectedDate != null && selectedTime != null) {
        final notificationDateTime = DateTime(
          selectedDate!.year,
          selectedDate!.month,
          selectedDate!.day,
          selectedTime!.hour,
          selectedTime!.minute,
        );

        final documentId =
            createdTask['documentId']?.toString() ?? '';

        if (documentId.isNotEmpty) {
          final notificationId =
          documentId.hashCode.abs();

          await NotificationService.scheduleTaskNotification(
            notificationId: notificationId,
            taskTitle: createdTask['title']?.toString() ??
                titleController.text.trim(),
            scheduledDate: notificationDateTime,
          );
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tâche créée avec succès !',
          ),
        ),
      );

      Navigator.pop(context);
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
  // BUILD
  // ============================================================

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
          'Ajouter une tâche',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),

        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ======================================================
            // TITRE
            // ======================================================

            const Text(
              'Titre',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: titleController,

              decoration: InputDecoration(
                hintText: 'Ex : Préparer la réunion',

                prefixIcon: const Icon(
                  Icons.title_outlined,
                ),

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),

                  borderSide: const BorderSide(
                    color: Color(0xFFE2E0E8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ======================================================
            // DESCRIPTION
            // ======================================================

            const Text(
              'Description',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: descriptionController,

              maxLines: 5,

              decoration: InputDecoration(
                hintText: 'Décrivez votre tâche...',

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),

                  borderSide: const BorderSide(
                    color: Color(0xFFE2E0E8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ======================================================
            // DATE
            // ======================================================

            const Text(
              'Date d’échéance',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            GestureDetector(
              onTap: selectDate,

              child: Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(12),

                  border: Border.all(
                    color: const Color(0xFFE2E0E8),
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        selectedDate == null
                            ? 'Choisir une date'
                            : '${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}',

                        style: TextStyle(
                          fontSize: 13,

                          color: selectedDate == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ======================================================
            // HEURE
            // ======================================================

            const Text(
              'Heure prévue',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            GestureDetector(
              onTap: selectTime,

              child: Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(12),

                  border: Border.all(
                    color: const Color(0xFFE2E0E8),
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_outlined,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        selectedTime == null
                            ? 'Choisir une heure'
                            : selectedTime!.format(context),

                        style: TextStyle(
                          fontSize: 13,

                          color: selectedTime == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ======================================================
            // PRIORITÉ
            // ======================================================

            const Text(
              'Priorité',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                _priorityButton(
                  'Haute',
                  Colors.red,
                ),

                const SizedBox(width: 8),

                _priorityButton(
                  'Moyenne',
                  Colors.orange,
                ),

                const SizedBox(width: 8),

                _priorityButton(
                  'Basse',
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 35),

            // ======================================================
            // AJOUTER
            // ======================================================

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton(
                onPressed: addTask,

                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  AppColors.primary,

                  foregroundColor: Colors.white,

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                ),

                child: const Text(
                  'Ajouter la tâche',

                  style: TextStyle(
                    fontSize: 15,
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

  // ============================================================
  // BOUTON PRIORITÉ
  // ============================================================

  Widget _priorityButton(
      String priority,
      Color color,
      ) {
    final selected =
        selectedPriority == priority;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedPriority = priority;
          });
        },

        child: Container(
          height: 42,

          decoration: BoxDecoration(
            color: selected
                ? color.withOpacity(0.12)
                : Colors.white,

            borderRadius:
            BorderRadius.circular(10),

            border: Border.all(
              color: selected
                  ? color
                  : const Color(0xFFE2E0E8),
            ),
          ),

          child: Center(
            child: Text(
              priority,

              style: TextStyle(
                fontSize: 12,

                fontWeight:
                FontWeight.w600,

                color: selected
                    ? color
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}