import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin
  _notifications =
  FlutterLocalNotificationsPlugin();

  // ============================================================
  // INITIALISATION
  // ============================================================

  static Future<void> initialize() async {
    // Initialiser les fuseaux horaires
    tz.initializeTimeZones();

    const AndroidInitializationSettings
    androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings,
    );
  }

  // ============================================================
  // DEMANDER LA PERMISSION
  // ============================================================

  static Future<void> requestPermission() async {
    final androidImplementation =
    _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation
        ?.requestNotificationsPermission();
  }

  // ============================================================
  // NOTIFICATION IMMEDIATE DE TEST
  // ============================================================

  static Future<void> showTestNotification() async {
    const AndroidNotificationDetails
    androidDetails =
    AndroidNotificationDetails(
      'gestaches_channel',
      'Gestaches',
      channelDescription:
      'Notifications des tâches Gestaches',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details =
    NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      1,
      'Gestaches',
      'Ceci est une notification de test.',
      details,
    );
  }

  // ============================================================
  // PROGRAMMER UNE NOTIFICATION DE TÂCHE
  // ============================================================

  static Future<void> scheduleTaskNotification({
    required int notificationId,
    required String taskTitle,
    required DateTime scheduledDate,
  }) async {
    final scheduledTime =
    tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    // Si la date est déjà passée, on ne programme rien.
    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const AndroidNotificationDetails
    androidDetails =
    AndroidNotificationDetails(
      'gestaches_tasks',
      'Rappels des tâches',
      channelDescription:
      'Notifications et rappels des tâches Gestaches',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details =
    NotificationDetails(
      android: androidDetails,
    );

    await _notifications.zonedSchedule(
      notificationId,
      'Gestaches',
      'N\'oubliez pas : $taskTitle',
      scheduledTime,
      details,
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // ============================================================
  // ANNULER UNE NOTIFICATION
  // ============================================================

  static Future<void> cancelTaskNotification(
      int notificationId,
      ) async {
    await _notifications.cancel(
      notificationId,
    );
  }

  // ============================================================
  // ANNULER TOUTES LES NOTIFICATIONS
  // ============================================================

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // ============================================================
// VERIFIER LES NOTIFICATIONS PROGRAMMEES
// ============================================================

  static Future<void> checkScheduledNotifications() async {
    final pending =
    await _notifications.pendingNotificationRequests();

    print(
      'NOTIFICATIONS PROGRAMMEES : ${pending.length}',
    );

    for (final notification in pending) {
      print(
        'ID: ${notification.id} | '
            'Titre: ${notification.title} | '
            'Corps: ${notification.body}',
      );
    }
  }
}