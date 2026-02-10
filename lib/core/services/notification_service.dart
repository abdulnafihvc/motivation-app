import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

/// Service for handling local notifications including background reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    // Android initialization settings
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
    debugPrint('✅ Notification service initialized');
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Request notification permissions (mainly for iOS)
  Future<bool> requestPermissions() async {
    if (!_initialized) await initialize();

    final androidImpl = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // Request exact alarm permission for Android 13+
    if (androidImpl != null) {
      await androidImpl.requestExactAlarmsPermission();
    }

    final iosImpl = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final result = await iosImpl?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    return result ?? true; // Android doesn't need explicit permission request
  }

  /// Schedule daily reminder notification
  Future<void> scheduleDailyReminder({
    required TimeOfDay time,
    String title = 'Habit Reminder',
    String body = 'Don\'t forget to complete your habits today!',
  }) async {
    if (!_initialized) await initialize();

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      0, // Notification ID for daily reminder
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminders',
          channelDescription: 'Daily habit reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );

    debugPrint(
        '✅ Daily reminder scheduled for ${time.format(tz.TZDateTime.now(tz.local) as BuildContext)}');
  }

  /// Schedule habit-specific reminder for incomplete habits
  Future<void> scheduleHabitReminder({
    required String habitId,
    required String habitTitle,
    required TimeOfDay time,
  }) async {
    if (!_initialized) await initialize();

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Use habit ID hash as notification ID
    final notificationId = habitId.hashCode;

    await _notifications.zonedSchedule(
      notificationId,
      'Habit Reminder: $habitTitle',
      'Time to work on your habit!',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminders',
          'Habit Reminders',
          channelDescription: 'Reminders for specific habits',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      payload: habitId,
    );

    debugPrint('✅ Habit reminder scheduled for $habitTitle at $time');
  }

  /// Schedule end-of-day reminder for incomplete habits
  Future<void> scheduleEndOfDayReminder({
    required int incompleteCount,
    required TimeOfDay time,
  }) async {
    if (!_initialized) await initialize();

    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      99, // Special ID for end-of-day reminder
      '⏰ Day Almost Over!',
      'You have $incompleteCount incomplete habit${incompleteCount == 1 ? '' : 's'}. Complete them now!',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'eod_reminder',
          'End of Day Reminders',
          channelDescription: 'Reminders for incomplete habits at end of day',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint(
        '✅ End-of-day reminder scheduled for $time ($incompleteCount incomplete)');
  }

  /// Send motivational notification
  Future<void> sendMotivationalNotification() async {
    if (!_initialized) await initialize();

    final quotes = [
      'Every day is a new opportunity to improve!',
      'Small steps lead to big changes!',
      'You\'re doing great! Keep it up!',
      'Consistency is the key to success!',
      'Believe in yourself!',
    ];

    final quote = quotes[DateTime.now().millisecond % quotes.length];

    await _notifications.show(
      1, // Notification ID for motivational message
      'Daily Motivation',
      quote,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_motivation',
          'Daily Motivation',
          channelDescription: 'Daily motivational messages',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Send immediate habit reminder for incomplete habits
  Future<void> sendHabitReminder({
    required String habitTitle,
    int notificationId = 100,
  }) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      notificationId,
      'Habit Reminder',
      'Don\'t forget: $habitTitle',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminders',
          'Habit Reminders',
          channelDescription: 'Reminders for specific habits',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Send streak reminder
  Future<void> sendStreakReminder(int streakDays) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      2, // Notification ID for streak reminder
      '🔥 Streak Alert!',
      'You have a $streakDays day streak! Don\'t break it!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_reminders',
          'Streak Reminders',
          channelDescription: 'Reminders to maintain your streak',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Send reward notification
  Future<void> sendRewardNotification(String rewardTitle) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      3, // Notification ID for rewards
      '🎁 Reward Unlocked!',
      'You can now claim: $rewardTitle',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reward_notifications',
          'Reward Notifications',
          channelDescription: 'Notifications about new rewards',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    debugPrint('🗑️ All notifications cancelled');
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Check and apply notification settings from SharedPreferences
  Future<void> applyNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // Get settings
    final habitReminders = prefs.getBool('notif_habit_reminders') ?? true;
    final hour = prefs.getInt('reminder_hour') ?? 9;
    final minute = prefs.getInt('reminder_minute') ?? 0;

    // Cancel all existing scheduled notifications
    await cancelAllNotifications();

    // Schedule daily reminder if enabled
    if (habitReminders) {
      await scheduleDailyReminder(
        time: TimeOfDay(hour: hour, minute: minute),
      );

      // Also schedule an end-of-day reminder (e.g., 9 PM)
      await scheduleEndOfDayReminder(
        incompleteCount: 0, // Will be updated when habits are checked
        time: const TimeOfDay(hour: 21, minute: 0),
      );
    }

    debugPrint('✅ Notification settings applied');
  }
}
