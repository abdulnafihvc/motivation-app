import '../../features/ranking/domain/entities/builder_path_level.dart';

/// Builder Path constants and utilities
class BuilderPathConstants {
  static const int minLevel = 1; // Foundation
  static const int maxLevel = 8; // Legacy

  /// Get all Builder Path levels in order
  static List<BuilderPathLevel> get allLevels => BuilderPathLevel.values;

  /// Get Builder Path level from number
  static BuilderPathLevel getLevel(int levelNumber) {
    return BuilderPathLevel.fromLevel(levelNumber);
  }

  /// Get Builder Path name from level number
  static String getLevelName(int levelNumber) {
    return getLevel(levelNumber).name;
  }

  /// Get Builder Path description from level number
  static String getLevelDescription(int levelNumber) {
    return getLevel(levelNumber).description;
  }

  /// Get Builder Path icon from level number
  static String getLevelIcon(int levelNumber) {
    return getLevel(levelNumber).icon;
  }

  /// Check if can promote from a level
  static bool canPromote(int levelNumber) {
    return levelNumber < maxLevel;
  }

  /// Get next level number
  static int? getNextLevel(int levelNumber) {
    if (!canPromote(levelNumber)) return null;
    return levelNumber + 1;
  }
}
