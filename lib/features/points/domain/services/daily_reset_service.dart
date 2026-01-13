import 'package:motivationapp/features/habits/domain/repositories/habit_repository.dart';
import 'package:motivationapp/features/points/presentation/providers/points_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyResetService {
  final HabitRepository habitRepository;
  final PointsProvider pointsProvider;
  final SharedPreferences prefs;

  static const String LAST_CALCULATION_DATE_KEY = 'LAST_CALCULATION_DATE';

  DailyResetService({
    required this.habitRepository,
    required this.pointsProvider,
    required this.prefs,
  });

  Future<void> checkAndRunDailyCalculation() async {
    final lastDateStr = prefs.getString(LAST_CALCULATION_DATE_KEY);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Check if we should run for "Yesterday"
    // Ideally, we run this if the saved date is before Today.
    // If saved date is null, maybe it is first run, so set it to today (don't calculate for past).

    if (lastDateStr == null) {
      // First run, just set today
      await prefs.setString(LAST_CALCULATION_DATE_KEY, today.toIso8601String());
      return;
    }

    final lastDate = DateTime.parse(lastDateStr);

    // If last date is strictly before today (ignoring time)
    if (lastDate.isBefore(today)) {
      // We need to calculate for the days missed.
      // For simplicity in MVP, let's just calculate for "Yesterday" if we missed it.
      // Or simply: Calculate points based on YESTERDAY'S performance.

      // Let's Find habits that were active yesterday.
      // Calculation Formula:
      // completionPercentage = (completedTasks / totalTasks) * 100
      // incompletePercentage = 100 - completionPercentage
      // netPoints = completionPercentage - incompletePercentage
      // minimum netPoints = 0

      // We need to know:
      // 1. Total active habits yesterday.
      // 2. Habits completed yesterday.

      final yesterday = today.subtract(const Duration(days: 1));
      final habits = await habitRepository.getHabits();

      if (habits.isEmpty) {
        await prefs.setString(
          LAST_CALCULATION_DATE_KEY,
          today.toIso8601String(),
        );
        return;
      }

      int totalTasks = 0;
      int completedTasks = 0;

      for (var habit in habits) {
        // Assume all habits were active yesterday for MVP
        // (In real app, check creation date)
        if (habit.createdAt.isAfter(today)) continue; // Created today, ignore

        totalTasks++;

        final completedYesterday = habit.completedDates.any(
          (d) =>
              d.year == yesterday.year &&
              d.month == yesterday.month &&
              d.day == yesterday.day,
        );

        if (completedYesterday) {
          completedTasks++;
        }
      }

      if (totalTasks > 0) {
        final completionPercentage = (completedTasks / totalTasks) * 100;
        final incompletePercentage = 100 - completionPercentage;
        final netPoints = (completionPercentage - incompletePercentage).round();

        final pointsToAward = netPoints > 0 ? netPoints : 0;

        if (pointsToAward > 0) {
          await pointsProvider.addPoints(pointsToAward);
        }
      }

      // Update last run to today
      await prefs.setString(LAST_CALCULATION_DATE_KEY, today.toIso8601String());
    }
  }
}
