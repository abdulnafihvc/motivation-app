/// Builder Path level enum (8 levels)
enum BuilderPathLevel {
  foundation(1, 'Foundation'),
  structure(2, 'Structure'),
  systems(3, 'Systems'),
  routine(4, 'Routine'),
  stability(5, 'Stability'),
  growth(6, 'Growth'),
  scale(7, 'Scale'),
  legacy(8, 'Legacy');

  final int level;
  final String name;

  const BuilderPathLevel(this.level, this.name);

  /// Get Builder Path level from level number
  static BuilderPathLevel fromLevel(int level) {
    return BuilderPathLevel.values.firstWhere(
      (e) => e.level == level,
      orElse: () => BuilderPathLevel.foundation,
    );
  }

  /// Get description for this level
  String get description {
    switch (this) {
      case BuilderPathLevel.foundation:
        return 'Starting your journey with solid fundamentals';
      case BuilderPathLevel.structure:
        return 'Building the framework for success';
      case BuilderPathLevel.systems:
        return 'Creating sustainable systems';
      case BuilderPathLevel.routine:
        return 'Mastering consistent daily routines';
      case BuilderPathLevel.stability:
        return 'Achieving unshakeable stability';
      case BuilderPathLevel.growth:
        return 'Expanding your potential';
      case BuilderPathLevel.scale:
        return 'Scaling your achievements';
      case BuilderPathLevel.legacy:
        return 'Building a lasting legacy';
    }
  }

  /// Get emoji icon for this level
  String get icon {
    switch (this) {
      case BuilderPathLevel.foundation:
        return '🏗️';
      case BuilderPathLevel.structure:
        return '🔨';
      case BuilderPathLevel.systems:
        return '⚙️';
      case BuilderPathLevel.routine:
        return '📅';
      case BuilderPathLevel.stability:
        return '🛡️';
      case BuilderPathLevel.growth:
        return '🌱';
      case BuilderPathLevel.scale:
        return '📈';
      case BuilderPathLevel.legacy:
        return '👑';
    }
  }

  /// Check if can promote from this level
  bool get canPromote => level < 8;

  /// Get next level
  BuilderPathLevel? get nextLevel {
    if (!canPromote) return null;
    return BuilderPathLevel.fromLevel(level + 1);
  }
}
