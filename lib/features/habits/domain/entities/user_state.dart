import 'package:flutter/material.dart';
import 'habit.dart';

/// Centralized user state containing all habit-related data
/// This ensures atomic updates and simplifies state management
class UserState {
  final int totalCoins;
  final int currentStreak;
  final DateTime lastResetDate;
  final List<Habit> habits;

  UserState({
    this.totalCoins = 0,
    this.currentStreak = 0,
    required this.lastResetDate,
    this.habits = const [],
  });

  /// Create a copy with optional field updates
  UserState copyWith({
    int? totalCoins,
    int? currentStreak,
    DateTime? lastResetDate,
    List<Habit>? habits,
  }) {
    return UserState(
      totalCoins: totalCoins ?? this.totalCoins,
      currentStreak: currentStreak ?? this.currentStreak,
      lastResetDate: lastResetDate ?? this.lastResetDate,
      habits: habits ?? this.habits,
    );
  }

  /// Serialize to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'totalCoins': totalCoins,
      'currentStreak': currentStreak,
      'lastResetDate': lastResetDate.toIso8601String(),
      'habits': habits.map((h) => _habitToJson(h)).toList(),
    };
  }

  /// Deserialize from JSON
  factory UserState.fromJson(Map<String, dynamic> json) {
    return UserState(
      totalCoins: json['totalCoins'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      lastResetDate: DateTime.parse(json['lastResetDate']),
      habits: (json['habits'] as List<dynamic>?)
              ?.map((h) => _habitFromJson(h as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Helper to convert Habit to JSON (handles all habit fields)
  static Map<String, dynamic> _habitToJson(Habit habit) {
    return {
      'id': habit.id,
      'title': habit.title,
      'description': habit.description,
      'createdAt': habit.createdAt.toIso8601String(),
      'completedDates':
          habit.completedDates.map((d) => d.toIso8601String()).toList(),
      'notes': habit.notes,
      'scheduledTime': habit.scheduledTime != null
          ? '${habit.scheduledTime!.hour.toString().padLeft(2, '0')}:${habit.scheduledTime!.minute.toString().padLeft(2, '0')}'
          : null,
      'repeatType': habit.repeatType.name,
    };
  }

  /// Helper to convert JSON to Habit
  static Habit _habitFromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      completedDates: (json['completedDates'] as List<dynamic>?)
              ?.map((d) => DateTime.parse(d))
              .toList() ??
          [],
      notes: json['notes'] ?? '',
      scheduledTime: json['scheduledTime'] != null
          ? _parseTimeOfDay(json['scheduledTime'])
          : null,
      repeatType: _parseRepeatType(json['repeatType']),
    );
  }

  static TimeOfDay? _parseTimeOfDay(String? timeString) {
    if (timeString == null) return null;
    final parts = timeString.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  static HabitRepeatType _parseRepeatType(String? type) {
    switch (type) {
      case 'weekdays':
        return HabitRepeatType.weekdays;
      case 'weekends':
        return HabitRepeatType.weekends;
      default:
        return HabitRepeatType.daily;
    }
  }
}
