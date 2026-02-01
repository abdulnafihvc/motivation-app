import 'package:flutter/foundation.dart';
import 'package:motivationapp/features/habits/domain/entities/habit.dart';
import 'package:motivationapp/features/habits/domain/entities/user_state.dart';
import 'package:motivationapp/features/habits/domain/repositories/habit_repository.dart';
import 'package:motivationapp/features/habits/domain/services/coin_calculation_service.dart';
import 'package:motivationapp/features/points/presentation/providers/points_provider.dart';

/// Service responsible for daily habit reset and coin calculation
///
/// Reset Flow:
/// 1. Check if reset needed (last reset was not today)
/// 2. Calculate coins based on yesterday's completion
/// 3. Update streak (increment if all completed, reset to 0 if any missed)
/// 4. Reset all habit completion states
/// 5. Update lastResetDate
/// 6. Save UserState and sync PointsProvider
class DailyResetService {
  final HabitRepository habitRepository;
  final PointsProvider pointsProvider;
  final CoinCalculationService coinCalculationService;

  DailyResetService({
    required this.habitRepository,
    required this.pointsProvider,
    required this.coinCalculationService,
  });

  /// Check if a reset should be performed
  /// Reset is needed if the last reset date is before today
  bool shouldPerformReset(DateTime lastResetDate) {
    final now = DateTime.now();
    final lastReset = DateTime(
      lastResetDate.year,
      lastResetDate.month,
      lastResetDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);

    return today.isAfter(lastReset);
  }

  /// Calculate number of days missed since last reset
  /// Used for handling multi-day offline scenarios
  int getDaysMissed(DateTime lastResetDate) {
    final now = DateTime.now();
    final lastReset = DateTime(
      lastResetDate.year,
      lastResetDate.month,
      lastResetDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);

    return today.difference(lastReset).inDays;
  }

  /// Main entry point - checks and runs daily calculation if needed
  Future<void> checkAndRunDailyCalculation() async {
    try {
      final userState = await habitRepository.getUserState();

      if (shouldPerformReset(userState.lastResetDate)) {
        final daysMissed = getDaysMissed(userState.lastResetDate);

        debugPrint('🔄 DailyReset: Performing reset. Days missed: $daysMissed');

        if (daysMissed == 1) {
          // Normal single-day reset
          await _performSingleDayReset(userState);
        } else {
          // Multiple days missed
          await _handleMultiDayReset(userState, daysMissed);
        }
      } else {
        debugPrint('✓ DailyReset: No reset needed, already reset today');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ DailyReset Error: $e');
      debugPrint(stackTrace.toString());
    }
  }

  /// Perform a single-day reset (normal case)
  Future<void> _performSingleDayReset(UserState currentState) async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    // Calculate coins earned from yesterday
    final coinsEarned = coinCalculationService.calculateDailyCoins(
      currentState.habits,
      forDate: yesterday,
    );

    debugPrint('💰 Coins earned yesterday: $coinsEarned');

    // Check if all applicable habits were completed yesterday
    final yesterdayHabits = currentState.habits.where((h) {
      if (h.createdAt.isAfter(yesterday)) return false;
      return h.shouldShowOnDay(yesterday);
    }).toList();

    final allCompleted = yesterdayHabits.isNotEmpty &&
        yesterdayHabits.every((habit) {
          final yesterdayDate =
              DateTime(yesterday.year, yesterday.month, yesterday.day);
          return habit.completedDates.any((date) =>
              date.year == yesterdayDate.year &&
              date.month == yesterdayDate.month &&
              date.day == yesterdayDate.day);
        });

    // Update streak
    final newStreak = allCompleted ? currentState.currentStreak + 1 : 0;

    debugPrint(
        '🔥 Streak: ${currentState.currentStreak} → $newStreak (all completed: $allCompleted)');

    // Clear today's completions from all habits
    final resetHabits = currentState.habits.map((habit) {
      final todayDate = DateTime(now.year, now.month, now.day);
      final filteredDates = habit.completedDates
          .where((date) => !(date.year == todayDate.year &&
              date.month == todayDate.month &&
              date.day == todayDate.day))
          .toList();

      return Habit(
        id: habit.id,
        title: habit.title,
        description: habit.description,
        createdAt: habit.createdAt,
        completedDates: filteredDates,
        notes: habit.notes,
        scheduledTime: habit.scheduledTime,
        repeatType: habit.repeatType,
      );
    }).toList();

    // Create new state
    final newState = currentState.copyWith(
      totalCoins: currentState.totalCoins + coinsEarned,
      currentStreak: newStreak,
      lastResetDate: now,
      habits: resetHabits,
    );

    // Save to repository
    await habitRepository.saveUserState(newState);

    // Sync with PointsProvider
    if (coinsEarned > 0) {
      await pointsProvider.addPoints(coinsEarned);
    }

    debugPrint('✅ DailyReset: Complete. Total coins: ${newState.totalCoins}');
  }

  /// Handle multi-day reset (user was offline for multiple days)
  Future<void> _handleMultiDayReset(
      UserState currentState, int daysMissed) async {
    final now = DateTime.now();
    int totalCoinsEarned = 0;
    int finalStreak = currentState.currentStreak;

    debugPrint('📅 MultiDay Reset: Processing $daysMissed days');

    // For the first missed day (the day right after last reset), calculate based on actual completion
    if (daysMissed >= 1) {
      // The first day after the last reset
      final firstDayAfterReset =
          currentState.lastResetDate.add(const Duration(days: 1));
      final coinsDay1 = coinCalculationService.calculateDailyCoins(
        currentState.habits,
        forDate: firstDayAfterReset,
      );
      totalCoinsEarned += coinsDay1;

      // Check if all habits were completed on that first day
      final firstDayHabits = currentState.habits.where((h) {
        if (h.createdAt.isAfter(firstDayAfterReset)) return false;
        return h.shouldShowOnDay(firstDayAfterReset);
      }).toList();

      final allCompletedDay1 = firstDayHabits.isNotEmpty &&
          firstDayHabits.every((habit) {
            final targetDate = DateTime(firstDayAfterReset.year,
                firstDayAfterReset.month, firstDayAfterReset.day);
            return habit.completedDates.any((date) =>
                date.year == targetDate.year &&
                date.month == targetDate.month &&
                date.day == targetDate.day);
          });

      finalStreak = allCompletedDay1 ? finalStreak + 1 : 0;

      debugPrint(
          '  Day 1 (${firstDayAfterReset.toString().split(' ')[0]}): $coinsDay1 coins, streak: $finalStreak');
    }

    // For subsequent days (day 2 onwards), assume all tasks were missed
    if (daysMissed > 1) {
      finalStreak = 0; // Streak breaks
      // No coins earned for days 2+
      debugPrint('  Days 2-$daysMissed: Assumed missed, streak broken');
    }

    // Clear today's completions
    final resetHabits = currentState.habits.map((habit) {
      final todayDate = DateTime(now.year, now.month, now.day);
      final filteredDates = habit.completedDates
          .where((date) => !(date.year == todayDate.year &&
              date.month == todayDate.month &&
              date.day == todayDate.day))
          .toList();

      return Habit(
        id: habit.id,
        title: habit.title,
        description: habit.description,
        createdAt: habit.createdAt,
        completedDates: filteredDates,
        notes: habit.notes,
        scheduledTime: habit.scheduledTime,
        repeatType: habit.repeatType,
      );
    }).toList();

    // Create new state
    final newState = currentState.copyWith(
      totalCoins: currentState.totalCoins + totalCoinsEarned,
      currentStreak: finalStreak,
      lastResetDate: now,
      habits: resetHabits,
    );

    // Save to repository
    await habitRepository.saveUserState(newState);

    // Sync with PointsProvider
    if (totalCoinsEarned > 0) {
      await pointsProvider.addPoints(totalCoinsEarned);
    }

    debugPrint(
        '✅ MultiDay Reset: Complete. Earned $totalCoinsEarned coins, Streak: $finalStreak');
  }
}
