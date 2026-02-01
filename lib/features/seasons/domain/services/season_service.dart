import 'package:shared_preferences/shared_preferences.dart';

class SeasonService {
  final SharedPreferences prefs;
  static const String _seasonNumberKey = 'current_season';
  static const String _seasonStartKey = 'season_start_date';
  static const int _seasonDurationDays = 30; // Each season lasts 30 days

  SeasonService({required this.prefs});

  /// Get current season number
  int getCurrentSeason() {
    return prefs.getInt(_seasonNumberKey) ?? 1;
  }

  /// Get season start date
  DateTime getSeasonStartDate() {
    final timestamp = prefs.getInt(_seasonStartKey);
    if (timestamp == null) {
      // First time - initialize season
      final now = DateTime.now();
      prefs.setInt(_seasonStartKey, now.millisecondsSinceEpoch);
      return now;
    }
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Get remaining days in current season
  int getDaysRemaining() {
    final startDate = getSeasonStartDate();
    final now = DateTime.now();
    final daysPassed = now.difference(startDate).inDays;
    final remaining = _seasonDurationDays - daysPassed;
    return remaining > 0 ? remaining : 0;
  }

  /// Check if season should end
  bool shouldEndSeason() {
    return getDaysRemaining() == 0;
  }

  /// End current season and start new one
  Future<int> startNewSeason() async {
    final currentSeason = getCurrentSeason();
    final newSeason = currentSeason + 1;
    final now = DateTime.now();

    await prefs.setInt(_seasonNumberKey, newSeason);
    await prefs.setInt(_seasonStartKey, now.millisecondsSinceEpoch);

    return newSeason;
  }

  /// Get season end date
  DateTime getSeasonEndDate() {
    final startDate = getSeasonStartDate();
    return startDate.add(const Duration(days: _seasonDurationDays));
  }

  /// Calculate bonus points for season end
  /// Based on user's rank and performance
  int calculateSeasonBonusPoints(int userRank, int totalPoints) {
    // Top 3 get bonus
    if (userRank == 1) return 500;
    if (userRank == 2) return 300;
    if (userRank == 3) return 150;

    // Everyone else gets a small bonus based on participation
    if (totalPoints > 0) return 50;

    return 0;
  }

  /// Get season name
  String getSeasonName(int seasonNumber) {
    final names = [
      'Spring Awakening',
      'Summer Momentum',
      'Autumn Harvest',
      'Winter Mastery',
      'New Beginnings',
      'Growth Sprint',
      'Achievement Quest',
      'Excellence Journey',
    ];

    // Cycle through names
    final index = (seasonNumber - 1) % names.length;
    return 'Season $seasonNumber: ${names[index]}';
  }
}
