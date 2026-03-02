import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';
import '../models/event_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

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
    if (_isInitialized) {
      return;
    }
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );
    await _notificationsPlugin.initialize(initializationSettings);
    await _requestPermissions();
    _isInitialized = true;
    logDebug('Notification service initialized.');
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
    logDebug(
      'Scheduled reminders for ${event.name} '
      '(${birthdayDate.toLocal()} / ${dayBeforeDate.toLocal()}).',
    );
  }

  Future<void> cancelBirthdayReminders(String eventId) async {
    await _notificationsPlugin.cancel(_sameDayNotificationId(eventId));
    await _notificationsPlugin.cancel(_dayBeforeNotificationId(eventId));
    logDebug('Cancelled reminders for $eventId');
  }

  int _sameDayNotificationId(String eventId) => eventId.hashCode & 0x7fffffff;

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

  Future<void> _requestPermissions() async {
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImplementation?.requestNotificationsPermission();
    await androidImplementation?.requestExactAlarmsPermission();

    final iosImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await iosImplementation?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
