import '../entities/morning_flow_data.dart';
import '../entities/habit.dart';

/// Helper service to prepare morning flow popup data
class MorningFlowHelper {
  /// Calculate missed habits from yesterday and prepare popup data
  static MorningFlowData? prepareMorningFlowData(List<Habit> habits) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayDate =
        DateTime(yesterday.year, yesterday.month, yesterday.day);

    // Get habits that should have been completed yesterday
    final yesterdayHabits = habits.where((h) {
      if (h.createdAt.isAfter(yesterday)) return false;
      return h.shouldShowOnDay(yesterday);
    }).toList();

    if (yesterdayHabits.isEmpty) return null;

    // Find missed habits
    final missedHabits = yesterdayHabits.where((habit) {
      final wasCompleted = habit.completedDates.any((date) =>
          date.year == yesterdayDate.year &&
          date.month == yesterdayDate.month &&
          date.day == yesterdayDate.day);
      return !wasCompleted;
    }).toList();

    final completedCount = yesterdayHabits.length - missedHabits.length;
    final totalCount = yesterdayHabits.length;

    // Calculate coins (simple formula: 10 coins per completed habit)
    final coinsEarned = completedCount * 10.0;

    // Punishment for missed habits (5 coins each)
    final coinsPunishment = missedHabits.length * 5.0;

    // Final coins
    final finalCoins = coinsEarned - coinsPunishment;

    // Select motivational quote
    final quote = _getMotivationalQuote(completedCount, totalCount);

    return MorningFlowData(
      missedHabits: missedHabits.map((h) => h.title).toList(),
      coinsEarned: coinsEarned,
      coinsPunishment: coinsPunishment,
      finalCoins: finalCoins,
      motivationalQuote: quote,
    );
  }

  static String _getMotivationalQuote(int completed, int total) {
    final completionRate = total > 0 ? (completed / total) : 0.0;

    if (completionRate == 1.0) {
      return _perfectDayQuotes[
          DateTime.now().millisecond % _perfectDayQuotes.length];
    } else if (completionRate >= 0.7) {
      return _goodDayQuotes[DateTime.now().millisecond % _goodDayQuotes.length];
    } else if (completionRate >= 0.3) {
      return _okayDayQuotes[DateTime.now().millisecond % _okayDayQuotes.length];
    } else {
      return _improvementQuotes[
          DateTime.now().millisecond % _improvementQuotes.length];
    }
  }

  static const _perfectDayQuotes = [
    "Perfect! You're crushing it! 🎉",
    "Flawless victory! Keep this momentum! 🏆",
    "100% completion! You're unstoppable! ⭐",
    "Amazing work! Every habit conquered! 💪",
  ];

  static const _goodDayQuotes = [
    "Great job! You're on the right track! 🌟",
    "Solid effort! Keep building that consistency! 💪",
    "Well done! Small wins lead to big victories! 🎯",
    "Nice work! You're getting better every day! ✨",
  ];

  static const _okayDayQuotes = [
    "Not bad! There's always room to grow! 🌱",
    "Keep trying! Progress over perfection! 🚀",
    "Good start! Let's aim higher tomorrow! 💫",
    "You're learning! Keep pushing forward! 🎯",
  ];

  static const _improvementQuotes = [
    "Today is a new day! Fresh start! 🌅",
    "Every day is a chance to improve! 💪",
    "Don't give up! Success is built daily! 🏗️",
    "Learn from yesterday, conquer today! 🎯",
  ];
}
