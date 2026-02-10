/// Season name generator for creating unique season names
class SeasonConstants {
  static const int seasonDurationDays = 90; // 3 months

  /// List of rotating season names
  static const List<String> seasonNames = [
    'Spring Awakening',
    'Summer Momentum',
    'Autumn Harvest',
    'Winter Mastery',
    'Phoenix Rising',
    'Mountain Summit',
    'Ocean Depths',
    'Skyward Journey',
    'Forest Wisdom',
    'Desert Resilience',
    'Arctic Endurance',
    'Tropical Growth',
  ];

  /// Generate season name for a given season number
  static String generateSeasonName(int seasonNumber) {
    final index = (seasonNumber - 1) % seasonNames.length;
    return 'Season $seasonNumber: ${seasonNames[index]}';
  }

  /// Calculate how many weeks are in a season
  static int get weeksPerSeason => (seasonDurationDays / 7).floor(); // 12 weeks
}
