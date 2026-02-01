import '../entities/leaderboard_user.dart';

abstract class LeaderboardRepository {
  /// Get all users in the leaderboard, sorted by rank
  Future<List<LeaderboardUser>> getLeaderboard();

  /// Update the current user's ranking
  Future<void> updateUserRank(String userId, int streak, int totalPoints);

  /// Recalculate all rankings based on current data
  Future<void> recalculateRankings();

  /// Reset leaderboard for new season
  Future<void> resetForNewSeason();
}
