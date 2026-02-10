import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum HabitRepeatType {
  daily,
  weekdays,
  weekends,
}

class Habit {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final List<DateTime> completedDates;
  final String notes;

  // Time scheduling fields
  @Deprecated('Use fromTime and toTime for time ranges')
  final TimeOfDay? scheduledTime;
  final TimeOfDay? fromTime;
  final TimeOfDay? toTime;

  // Manual ordering for untimed habits
  final int? manualOrder;

  final HabitRepeatType repeatType;

  Habit({
    required this.id,
    required this.title,
    this.description = '',
    required this.createdAt,
    this.completedDates = const [],
    this.notes = '',
    this.scheduledTime,
    this.fromTime,
    this.toTime,
    this.manualOrder,
    this.repeatType = HabitRepeatType.daily,
  });

  factory Habit.create({
    required String title,
    String description = '',
    String notes = '',
    TimeOfDay? scheduledTime,
    TimeOfDay? fromTime,
    TimeOfDay? toTime,
    int? manualOrder,
    HabitRepeatType repeatType = HabitRepeatType.daily,
  }) {
    return Habit(
      id: const Uuid().v4(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      completedDates: [],
      notes: notes,
      scheduledTime: scheduledTime,
      fromTime: fromTime,
      toTime: toTime,
      manualOrder: manualOrder,
      repeatType: repeatType,
    );
  }

  /// Create a copy with optional field updates
  Habit copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    List<DateTime>? completedDates,
    String? notes,
    TimeOfDay? scheduledTime,
    TimeOfDay? fromTime,
    TimeOfDay? toTime,
    int? manualOrder,
    HabitRepeatType? repeatType,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      completedDates: completedDates ?? this.completedDates,
      notes: notes ?? this.notes,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      fromTime: fromTime ?? this.fromTime,
      toTime: toTime ?? this.toTime,
      manualOrder: manualOrder ?? this.manualOrder,
      repeatType: repeatType ?? this.repeatType,
    );
  }

  // Check if completed today
  bool get isCompletedToday {
    if (completedDates.isEmpty) return false;
    final now = DateTime.now();
    return completedDates.any((date) =>
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day);
  }

  // Get current streak
  int get streak {
    // Basic streak calculation
    if (completedDates.isEmpty) return 0;

    // Placeholder, implementing robust logic in utility later
    return 0;
  }

  // Check if habit should be shown on a given day based on repeat type
  bool shouldShowOnDay(DateTime date) {
    switch (repeatType) {
      case HabitRepeatType.daily:
        return true;
      case HabitRepeatType.weekdays:
        // Monday = 1, Friday = 5
        return date.weekday >= 1 && date.weekday <= 5;
      case HabitRepeatType.weekends:
        // Saturday = 6, Sunday = 7
        return date.weekday >= 6 && date.weekday <= 7;
    }
  }

  // Get formatted time string
  String? get formattedTime {
    if (scheduledTime == null) return null;
    final hour = scheduledTime!.hour.toString().padLeft(2, '0');
    final minute = scheduledTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Check if habit has any time scheduled (either range or single time)
  bool get hasTimed {
    return fromTime != null || toTime != null || scheduledTime != null;
  }

  /// Get display time string (supports time range and single time)
  String? get displayTime {
    if (fromTime != null && toTime != null) {
      // Time range format: "08:00 - 09:00"
      final fromStr =
          '${fromTime!.hour.toString().padLeft(2, '0')}:${fromTime!.minute.toString().padLeft(2, '0')}';
      final toStr =
          '${toTime!.hour.toString().padLeft(2, '0')}:${toTime!.minute.toString().padLeft(2, '0')}';
      return '$fromStr - $toStr';
    } else if (fromTime != null) {
      // Single from time: "08:00"
      return '${fromTime!.hour.toString().padLeft(2, '0')}:${fromTime!.minute.toString().padLeft(2, '0')}';
    } else if (scheduledTime != null) {
      // Legacy scheduled time: "08:00"
      return formattedTime;
    }
    return null;
  }

  /// Get effective time for sorting (prioritize fromTime, then scheduledTime)
  TimeOfDay? get effectiveTime {
    return fromTime ?? scheduledTime;
  }
}
