import '../../../habits/domain/entities/habit.dart';

/// Time ranges for statistics
enum TimeRange {
  daily,
  weekly,
  monthly,
  yearly,
  lifetime,
}

/// Schedule filter types
enum ScheduleFilter {
  all,
  daily,
  weekday,
  weekend,
}

/// Consistency levels based on completion percentage
enum ConsistencyLevel {
  excellent, // 80-100%
  needsImprovement, // 50-79%
  requiresAttention, // <50%
}

/// Statistics for a single habit
class HabitStatistics {
  final Habit habit;
  final int completedDays;
  final int totalDays;
  final double percentage;
  final ConsistencyLevel consistencyLevel;

  HabitStatistics({
    required this.habit,
    required this.completedDays,
    required this.totalDays,
    required this.percentage,
    required this.consistencyLevel,
  });
}

/// Utility class for calculating habit statistics
class HabitStatisticsCalculator {
  /// Calculate statistics for a habit within a time range
  static HabitStatistics calculateHabitStats(
    Habit habit,
    TimeRange timeRange,
  ) {
    final now = DateTime.now();
    final startDate = _getStartDate(now, timeRange);

    final totalDays = _getApplicableDays(habit, startDate, now);
    final completedDays = _getCompletedDaysInRange(habit, startDate, now);

    final percentage = totalDays > 0 ? (completedDays / totalDays) * 100 : 0.0;
    final consistencyLevel = _getConsistencyLevel(percentage);

    return HabitStatistics(
      habit: habit,
      completedDays: completedDays,
      totalDays: totalDays,
      percentage: percentage,
      consistencyLevel: consistencyLevel,
    );
  }

  /// Get the start date for a given time range
  static DateTime _getStartDate(DateTime now, TimeRange timeRange) {
    switch (timeRange) {
      case TimeRange.daily:
        // For daily, we want to show today's statistics only
        // Return the start of today
        return DateTime(now.year, now.month, now.day);
      case TimeRange.weekly:
        // Last 7 days including today
        final startDate = now.subtract(const Duration(days: 6));
        return DateTime(startDate.year, startDate.month, startDate.day);
      case TimeRange.monthly:
        // Last 30 days including today
        final startDate = now.subtract(const Duration(days: 29));
        return DateTime(startDate.year, startDate.month, startDate.day);
      case TimeRange.yearly:
        // Last 365 days including today
        final startDate = now.subtract(const Duration(days: 364));
        return DateTime(startDate.year, startDate.month, startDate.day);
      case TimeRange.lifetime:
        // Use habit creation date as start (filtered in _getApplicableDays)
        return DateTime(1970, 1, 1);
    }
  }

  /// Get total applicable days based on habit's repeat type
  static int _getApplicableDays(
      Habit habit, DateTime startDate, DateTime endDate) {
    // Ensure we don't count days before the habit was created
    final effectiveStartDate =
        startDate.isBefore(habit.createdAt) ? habit.createdAt : startDate;

    if (effectiveStartDate.isAfter(endDate)) {
      return 0;
    }

    int applicableDays = 0;
    DateTime currentDate = DateTime(
      effectiveStartDate.year,
      effectiveStartDate.month,
      effectiveStartDate.day,
    );
    final normalizedEndDate =
        DateTime(endDate.year, endDate.month, endDate.day);

    while (currentDate.isBefore(normalizedEndDate) ||
        currentDate.isAtSameMomentAs(normalizedEndDate)) {
      if (habit.shouldShowOnDay(currentDate)) {
        applicableDays++;
      }
      currentDate = currentDate.add(const Duration(days: 1));
    }

    return applicableDays;
  }

  /// Get completed days within a date range
  static int _getCompletedDaysInRange(
    Habit habit,
    DateTime startDate,
    DateTime endDate,
  ) {
    return habit.completedDates.where((date) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final normalizedStart =
          DateTime(startDate.year, startDate.month, startDate.day);
      final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);

      return (normalizedDate.isAfter(normalizedStart) ||
              normalizedDate.isAtSameMomentAs(normalizedStart)) &&
          (normalizedDate.isBefore(normalizedEnd) ||
              normalizedDate.isAtSameMomentAs(normalizedEnd));
    }).length;
  }

  /// Determine consistency level based on percentage
  static ConsistencyLevel _getConsistencyLevel(double percentage) {
    if (percentage >= 80) {
      return ConsistencyLevel.excellent;
    } else if (percentage >= 50) {
      return ConsistencyLevel.needsImprovement;
    } else {
      return ConsistencyLevel.requiresAttention;
    }
  }

  /// Filter habits by schedule type
  static List<Habit> filterHabitsBySchedule(
    List<Habit> habits,
    ScheduleFilter filter,
  ) {
    switch (filter) {
      case ScheduleFilter.all:
        return habits;
      case ScheduleFilter.daily:
        return habits
            .where((h) => h.repeatType == HabitRepeatType.daily)
            .toList();
      case ScheduleFilter.weekday:
        return habits
            .where((h) => h.repeatType == HabitRepeatType.weekdays)
            .toList();
      case ScheduleFilter.weekend:
        return habits
            .where((h) => h.repeatType == HabitRepeatType.weekends)
            .toList();
    }
  }

  /// Get display text for time range
  static String getTimeRangeText(TimeRange timeRange) {
    switch (timeRange) {
      case TimeRange.daily:
        return 'Daily';
      case TimeRange.weekly:
        return 'Weekly';
      case TimeRange.monthly:
        return 'Monthly';
      case TimeRange.yearly:
        return 'Yearly';
      case TimeRange.lifetime:
        return 'Lifetime';
    }
  }

  /// Get display text for schedule filter
  static String getScheduleFilterText(ScheduleFilter filter) {
    switch (filter) {
      case ScheduleFilter.all:
        return 'All Habits';
      case ScheduleFilter.daily:
        return 'Daily';
      case ScheduleFilter.weekday:
        return 'Weekday';
      case ScheduleFilter.weekend:
        return 'Weekend';
    }
  }

  /// Get consistency level text
  static String getConsistencyText(ConsistencyLevel level) {
    switch (level) {
      case ConsistencyLevel.excellent:
        return 'Excellent';
      case ConsistencyLevel.needsImprovement:
        return 'Needs Improvement';
      case ConsistencyLevel.requiresAttention:
        return 'Requires Attention';
    }
  }
}
