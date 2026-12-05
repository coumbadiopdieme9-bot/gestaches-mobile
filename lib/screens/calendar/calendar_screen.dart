import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),

      // ==========================================================
      // APP BAR
      // ==========================================================

      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F7FF),
        elevation: 0,

        title: Text(
          l10n.calendar,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ==========================================================
      // CORPS
      // ==========================================================

      body: Column(
        children: [
          // ======================================================
          // CALENDRIER
          // ======================================================

          CalendarDatePicker(
            initialDate: selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),

            onDateChanged: (date) {
              setState(() {
                selectedDate = date;
              });
            },
          ),

          const SizedBox(height: 10),

          // ======================================================
          // DATE SÉLECTIONNÉE
          // ======================================================

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),

            child: Align(
              alignment: Alignment.centerLeft,

              child: Text(
                '${l10n.calendarTasks} '
                    '${selectedDate.day}/'
                    '${selectedDate.month}/'
                    '${selectedDate.year}',

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ======================================================
          // AUCUNE TÂCHE
          // ======================================================

          Expanded(
            child: Center(
              child: Text(
                l10n.noTasksForDate,

                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}