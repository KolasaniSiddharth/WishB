import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/constants/app_constants.dart';
import '../models/event_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationDetails _androidNotificationDetails =
      AndroidNotificationDetails(
    'birthday_reminders',
    'Birthday Reminders',
    channelDescription: 'Notifications for upcoming birthdays',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidNotificationDetails,
  );

  Future<void> initialize() async {
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );
    await _notificationsPlugin.initialize(initializationSettings);
  }

  Future<void> scheduleBirthdayReminders(EventModel event) async {
    await cancelBirthdayReminders(event.id);

    final birthdayDate = _nextScheduleDate(event.nextOccurrence);
    final dayBeforeDate = _nextScheduleDate(
      event.nextOccurrence.subtract(
        const Duration(days: AppConstants.dayBeforeReminderOffset),
      ),
    );

    await _notificationsPlugin.zonedSchedule(
      _sameDayNotificationId(event.id),
      'Birthday today: ${event.name}',
      'Don\'t forget to wish ${event.name} a happy birthday!',
      birthdayDate,
      _notificationDetails,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );

    await _notificationsPlugin.zonedSchedule(
      _dayBeforeNotificationId(event.id),
      'Birthday tomorrow: ${event.name}',
      '${event.name}\'s birthday is tomorrow.',
      dayBeforeDate,
      _notificationDetails,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelBirthdayReminders(String eventId) async {
    await _notificationsPlugin.cancel(_sameDayNotificationId(eventId));
    await _notificationsPlugin.cancel(_dayBeforeNotificationId(eventId));
  }

  int _sameDayNotificationId(String eventId) =>
      eventId.hashCode & 0x7fffffff;

  int _dayBeforeNotificationId(String eventId) =>
      (eventId.hashCode & 0x7fffffff) + 100000;

  tz.TZDateTime _nextScheduleDate(DateTime sourceDate) {
    final now = DateTime.now();
    var scheduled = DateTime(
      now.year,
      sourceDate.month,
      sourceDate.day,
      AppConstants.reminderHour,
    );

    if (scheduled.isBefore(now)) {
      scheduled = DateTime(
        now.year + 1,
        sourceDate.month,
        sourceDate.day,
        AppConstants.reminderHour,
      );
    }

    return tz.TZDateTime.from(scheduled, tz.local);
  }
}
