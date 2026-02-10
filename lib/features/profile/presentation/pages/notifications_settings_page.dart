import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/notification_service.dart';

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});

  @override
  State<NotificationsSettingsPage> createState() =>
      _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  bool _habitReminders = true;
  bool _dailyMotivation = true;
  bool _streakReminders = true;
  bool _rewardNotifications = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    // Initialize notification service and request permissions
    final notificationService = NotificationService();
    await notificationService.initialize();
    await notificationService.requestPermissions();

    // Load saved settings
    await _loadSettings();

    setState(() {
      _isInitializing = false;
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _habitReminders = prefs.getBool('notif_habit_reminders') ?? true;
      _dailyMotivation = prefs.getBool('notif_daily_motivation') ?? true;
      _streakReminders = prefs.getBool('notif_streak_reminders') ?? true;
      _rewardNotifications = prefs.getBool('notif_rewards') ?? false;
      final hour = prefs.getInt('reminder_hour') ?? 9;
      final minute = prefs.getInt('reminder_minute') ?? 0;
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_habit_reminders', _habitReminders);
    await prefs.setBool('notif_daily_motivation', _dailyMotivation);
    await prefs.setBool('notif_streak_reminders', _streakReminders);
    await prefs.setBool('notif_rewards', _rewardNotifications);
    await prefs.setInt('reminder_hour', _reminderTime.hour);
    await prefs.setInt('reminder_minute', _reminderTime.minute);

    // Apply notification settings (schedule/cancel as needed)
    final notificationService = NotificationService();
    await notificationService.applyNotificationSettings();

    // Show confirmation
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification settings saved'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _selectReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
      await _saveSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _isInitializing
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notification Settings',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('Habit Reminders'),
                        subtitle:
                            const Text('Get notified about incomplete habits'),
                        value: _habitReminders,
                        onChanged: (value) async {
                          setState(() => _habitReminders = value);
                          await _saveSettings();
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Daily Motivation'),
                        subtitle:
                            const Text('Receive motivational messages daily'),
                        value: _dailyMotivation,
                        onChanged: (value) async {
                          setState(() => _dailyMotivation = value);
                          await _saveSettings();
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Streak Reminders'),
                        subtitle: const Text('Don\'t lose your streak!'),
                        value: _streakReminders,
                        onChanged: (value) async {
                          setState(() => _streakReminders = value);
                          await _saveSettings();
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Reward Notifications'),
                        subtitle: const Text('New rewards available'),
                        value: _rewardNotifications,
                        onChanged: (value) async {
                          setState(() => _rewardNotifications = value);
                          await _saveSettings();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reminder Time',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.access_time),
                        title: const Text('Daily reminder time'),
                        trailing: Text(
                          _reminderTime.format(context),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: _selectReminderTime,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Test notification button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Test Notifications',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _sendTestNotification,
                          icon: const Icon(Icons.notification_add),
                          label: const Text('Send Test Notification'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap to send a test notification and verify it\'s working',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Note: Notifications require app permissions. Make sure notifications are enabled in your device settings.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _sendTestNotification() async {
    final notificationService = NotificationService();
    await notificationService.initialize();

    await notificationService.sendMotivationalNotification();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Test notification sent! Check your notification tray.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}
