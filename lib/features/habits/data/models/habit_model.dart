import 'package:flutter/material.dart';
import 'package:motivationapp/features/habits/domain/entities/habit.dart';

class HabitModel extends Habit {
  HabitModel({
    required super.id,
    required super.title,
    super.description,
    required super.createdAt,
    super.completedDates,
    super.notes,
    super.scheduledTime,
    super.fromTime,
    super.toTime,
    super.manualOrder,
    super.repeatType,
  });

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse time from string format "HH:mm"
    TimeOfDay? _parseTime(String? timeStr) {
      if (timeStr == null) return null;
      final parts = timeStr.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    // Parse scheduled time from string format "HH:mm"
    TimeOfDay? scheduledTime = _parseTime(json['scheduledTime']);
    TimeOfDay? fromTime = _parseTime(json['fromTime']);
    TimeOfDay? toTime = _parseTime(json['toTime']);

    // Migration: if scheduledTime exists but fromTime doesn't, copy to fromTime
    if (scheduledTime != null && fromTime == null) {
      fromTime = scheduledTime;
    }

    // Parse repeat type from string, default to daily for backward compatibility
    HabitRepeatType repeatType = HabitRepeatType.daily;
    if (json['repeatType'] != null) {
      switch (json['repeatType'] as String) {
        case 'daily':
          repeatType = HabitRepeatType.daily;
          break;
        case 'weekdays':
          repeatType = HabitRepeatType.weekdays;
          break;
        case 'weekends':
          repeatType = HabitRepeatType.weekends;
          break;
      }
    }

    return HabitModel(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      completedDates: (json['completedDates'] as List<dynamic>?)
              ?.map((e) => DateTime.parse(e))
              .toList() ??
          [],
      notes: json['notes'] ?? '',
      scheduledTime: scheduledTime,
      fromTime: fromTime,
      toTime: toTime,
      manualOrder: json['manualOrder'],
      repeatType: repeatType,
    );
  }

  Map<String, dynamic> toJson() {
    String? repeatTypeString;
    switch (repeatType) {
      case HabitRepeatType.daily:
        repeatTypeString = 'daily';
        break;
      case HabitRepeatType.weekdays:
        repeatTypeString = 'weekdays';
        break;
      case HabitRepeatType.weekends:
        repeatTypeString = 'weekends';
        break;
    }

    // Helper to format time as "HH:mm"
    String? _formatTime(TimeOfDay? time) {
      if (time == null) return null;
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }

    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'completedDates': completedDates.map((e) => e.toIso8601String()).toList(),
      'notes': notes,
      'scheduledTime': _formatTime(scheduledTime),
      'fromTime': _formatTime(fromTime),
      'toTime': _formatTime(toTime),
      'manualOrder': manualOrder,
      'repeatType': repeatTypeString,
    };
  }
}
