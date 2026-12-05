import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';

class EditTaskScreen extends StatefulWidget {
  final String documentId;
  final String title;
  final String description;
  final DateTime date;
  final String priority;
  final bool completed;

  const EditTaskScreen({
    super.key,
    required this.documentId,
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.completed,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  late DateTime selectedDate;
  late TimeOfDay selectedTime;
  late String selectedPriority;
  late bool completed;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.title);
    descriptionController =
        TextEditingController(text: widget.description);

    selectedDate = widget.date;
    selectedTime = TimeOfDay(
      hour: widget.date.hour,
      minute: widget.date.minute,
    );
    selectedPriority = widget.priority;
    completed = widget.completed;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  int get notificationId {
    return widget.documentId.hashCode.abs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F7FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Modifier la tâche',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Titre',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Titre de la tâche',
                prefixIcon: const Icon(Icons.title),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Description',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Description de la tâche',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Date',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            InkWell(
              onTap: selectDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFE2E0E8),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),

                    const SizedBox(width: 12),

                    Text(
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    ),
                  ],
                ),
              ),
            ),


        const SizedBox(height: 20),

        const Text(
          'Heure',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        InkWell(
          onTap: selectTime,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFE2E0E8),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_outlined,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  selectedTime.format(context),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Priorité',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

            const SizedBox(height: 10),

            Row(
              children: [
                _priorityButton('Haute'),
                const SizedBox(width: 8),
                _priorityButton('Moyenne'),
                const SizedBox(width: 8),
                _priorityButton('Basse'),
              ],
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final finalDateTime = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    selectedDate.day,
                    selectedTime.hour,
                    selectedTime.minute,
                  );

                  try {
                    await ApiService.updateTask(
                      documentId: widget.documentId,
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim(),
                      date: finalDateTime.toIso8601String(),
                      priority: selectedPriority,
                      completed: completed,
                    );

                    // Annuler l'ancienne notification
                    await NotificationService.cancelTaskNotification(
                      notificationId,
                    );

                    // Programmer la nouvelle notification
                    if (!completed &&
                        finalDateTime.isAfter(DateTime.now())) {
                      await NotificationService.scheduleTaskNotification(
                        notificationId: notificationId,
                        taskTitle: titleController.text.trim(),
                        scheduledDate: finalDateTime,
                      );
                    }

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tâche modifiée avec succès'),
                      ),
                    );

                    Navigator.pop(context, true);
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          e.toString().replaceFirst('Exception: ', ''),
                        ),
                      ),
                    );
                  }
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Enregistrer',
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

  Widget _priorityButton(String priority) {
    final bool selected = selectedPriority == priority;

    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            selectedPriority = priority;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor:
          selected ? AppColors.primary : Colors.white,
          foregroundColor:
          selected ? Colors.white : AppColors.textPrimary,
          side: BorderSide(
            color: selected
                ? AppColors.primary
                : const Color(0xFFE2E0E8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: Text(priority),
      ),
    );
  }
}