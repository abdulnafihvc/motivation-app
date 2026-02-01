import '../entities/habit.dart';
import '../entities/coin_calculation_result.dart';

/// Service for calculating coins based on habit completion
///
/// Formula:
/// - coinPerTask = 100 / totalHabits
/// - baseCoins = completedTasks × coinPerTask
/// - punishment = missedTasks × coinPerTask
/// - finalCoins = max(0, baseCoins - punishment)
///
/// Key: Each missed task costs DOUBLE (not earned + punished)
class CoinCalculationService {
  static const int MAX_COINS_PER_DAY = 100;

  /// Calculate daily coins based on habit completion
  ///
  /// Examples:
  /// - 10 tasks, 10 completed: 100 - 0 = 100 coins
  /// - 10 tasks, 9 completed: 90 - 10 = 80 coins
  /// - 8 tasks, 7 completed: 87.5 - 12.5 = 75 coins
  /// - 4 tasks, 3 completed: 75 - 25 = 50 coins
  int calculateDailyCoins(List<Habit> habits, {DateTime? forDate}) {
    if (habits.isEmpty) return 0;

    final targetDate = forDate ?? DateTime.now();
    final targetDay = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );

    // Filter habits that should be active on the target date
    final activeHabits = habits.where((h) {
      // Skip habits created after target date
      if (h.createdAt.isAfter(targetDate)) return false;
      // Check if habit should show on this day
      return h.shouldShowOnDay(targetDate);
    }).toList();

    if (activeHabits.isEmpty) return 0;

    final totalHabits = activeHabits.length;

    // Count completed habits for target date
    final completedHabits = activeHabits.where((habit) {
      return habit.completedDates.any((date) =>
          date.year == targetDay.year &&
          date.month == targetDay.month &&
          date.day == targetDay.day);
    }).length;

    final missedHabits = totalHabits - completedHabits;

    // Calculate coin value per task
    final double coinPerTask = MAX_COINS_PER_DAY / totalHabits;

    // Base coins earned from completed tasks
    final double baseCoins = completedHabits * coinPerTask;

    // Punishment for missed tasks
    final double punishment = missedHabits * coinPerTask;

    // Final calculation (cannot be negative)
    final double finalCoins = baseCoins - punishment;
    final int result = finalCoins < 0 ? 0 : finalCoins.round();

    return result;
  }

  /// Calculate coins with detailed breakdown for debugging/display
  CoinCalculationResult calculateCoinsDetailed(
    List<Habit> habits, {
    DateTime? forDate,
  }) {
    if (habits.isEmpty) {
      return CoinCalculationResult(
        baseCoins: 0,
        punishment: 0,
        finalCoins: 0,
        coinPerTask: 0.0,
        completedCount: 0,
        missedCount: 0,
        totalHabits: 0,
      );
    }

    final targetDate = forDate ?? DateTime.now();
    final targetDay = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );

    // Filter active habits
    final activeHabits = habits.where((h) {
      if (h.createdAt.isAfter(targetDate)) return false;
      return h.shouldShowOnDay(targetDate);
    }).toList();

    if (activeHabits.isEmpty) {
      return CoinCalculationResult(
        baseCoins: 0,
        punishment: 0,
        finalCoins: 0,
        coinPerTask: 0.0,
        completedCount: 0,
        missedCount: 0,
        totalHabits: 0,
      );
    }

    final totalHabits = activeHabits.length;
    final completedCount = activeHabits.where((habit) {
      return habit.completedDates.any((date) =>
          date.year == targetDay.year &&
          date.month == targetDay.month &&
          date.day == targetDay.day);
    }).length;
    final missedCount = totalHabits - completedCount;

    final double coinPerTask = MAX_COINS_PER_DAY / totalHabits;

    final int baseCoins = (completedCount * coinPerTask).round();
    final int punishment = (missedCount * coinPerTask).round();
    final int finalCoins = (baseCoins - punishment).clamp(0, MAX_COINS_PER_DAY);

    return CoinCalculationResult(
      baseCoins: baseCoins,
      punishment: punishment,
      finalCoins: finalCoins,
      coinPerTask: coinPerTask,
      completedCount: completedCount,
      missedCount: missedCount,
      totalHabits: totalHabits,
    );
  }

  /// Calculate current progress percentage for today
  double calculateCurrentProgress(List<Habit> habits) {
    if (habits.isEmpty) return 0.0;

    final now = DateTime.now();
    final activeHabits = habits.where((h) => h.shouldShowOnDay(now)).toList();

    if (activeHabits.isEmpty) return 0.0;

    final completed = activeHabits.where((h) => h.isCompletedToday).length;
    final total = activeHabits.length;

    return (completed / total) * 100.0;
  }

  /// Get formatted progress percentage string
  String getProgressPercentage(List<Habit> habits) {
    final progress = calculateCurrentProgress(habits);
    return '${progress.toStringAsFixed(1)}%';
  }

  /// Calculate coin value per task for display
  double getCoinValuePerTask(List<Habit> habits) {
    final now = DateTime.now();
    final activeHabits = habits.where((h) => h.shouldShowOnDay(now)).toList();

    if (activeHabits.isEmpty) return 0.0;
    return MAX_COINS_PER_DAY / activeHabits.length;
  }
}
