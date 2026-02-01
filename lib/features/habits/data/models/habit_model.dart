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
    super.repeatType,
  });

  factory HabitModel.fromJson(Map<String, dynamic> json) {
    // Parse scheduled time from string format "HH:mm"
    TimeOfDay? scheduledTime;
    if (json['scheduledTime'] != null) {
      final parts = (json['scheduledTime'] as String).split(':');
      scheduledTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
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

    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'completedDates': completedDates.map((e) => e.toIso8601String()).toList(),
      'notes': notes,
      'scheduledTime': scheduledTime != null
          ? '${scheduledTime!.hour.toString().padLeft(2, '0')}:${scheduledTime!.minute.toString().padLeft(2, '0')}'
          : null,
      'repeatType': repeatTypeString,
    };
  }
}
