import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/entities/leaderboard_user.dart';
import '../../domain/repositories/leaderboard_repository.dart';

class LeaderboardRepositoryImpl implements LeaderboardRepository {
  final SharedPreferences prefs;
  static const String _leaderboardKey = 'leaderboard_users';
  static const String _currentUserIdKey = 'current_user_id';

  LeaderboardRepositoryImpl({required this.prefs});

  @override
  Future<List<LeaderboardUser>> getLeaderboard() async {
    final String? jsonString = prefs.getString(_leaderboardKey);
    if (jsonString == null) {
      // Initialize with current user
      final currentUser = await _getCurrentUser();
      final users = [currentUser];
      await _saveLeaderboard(users);
      return users;
    }

    final List<dynamic> jsonList = json.decode(jsonString);
    final users = jsonList
        .map((json) => LeaderboardUser.fromJson(json as Map<String, dynamic>))
        .toList();

    // Sort by streak (descending), then by totalPoints (descending)
    users.sort((a, b) {
      final streakComparison = b.streak.compareTo(a.streak);
      if (streakComparison != 0) return streakComparison;
      return b.totalPoints.compareTo(a.totalPoints);
    });

    // Assign ranks
    for (int i = 0; i < users.length; i++) {
      users[i] = users[i].copyWith(rank: i + 1);
    }

    return users;
  }

  @override
  Future<void> updateUserRank(
      String userId, int streak, int totalPoints) async {
    final users = await getLeaderboard();
    final userIndex = users.indexWhere((u) => u.id == userId);

    if (userIndex != -1) {
      users[userIndex] = users[userIndex].copyWith(
        streak: streak,
        totalPoints: totalPoints,
      );
    } else {
      // Add new user
      users.add(LeaderboardUser(
        id: userId,
        name: 'User $userId',
        streak: streak,
        rank: 0, // Will be recalculated
        isMe: userId == await _getCurrentUserId(),
        totalPoints: totalPoints,
      ));
    }

    await _saveLeaderboard(users);
    await recalculateRankings();
  }

  @override
  Future<void> recalculateRankings() async {
    final users = await getLeaderboard();
    await _saveLeaderboard(
        users); // This will trigger sorting and rank assignment
  }

  @override
  Future<void> resetForNewSeason() async {
    final users = await getLeaderboard();
    // Reset streaks but keep users
    final resetUsers = users.map((user) {
      return user.copyWith(streak: 0, totalPoints: 0);
    }).toList();
    await _saveLeaderboard(resetUsers);
  }

  Future<void> _saveLeaderboard(List<LeaderboardUser> users) async {
    final jsonList = users.map((user) => user.toJson()).toList();
    await prefs.setString(_leaderboardKey, json.encode(jsonList));
  }

  Future<String> _getCurrentUserId() async {
    final userId = prefs.getString(_currentUserIdKey);
    if (userId == null) {
      final newId = DateTime.now().millisecondsSinceEpoch.toString();
      await prefs.setString(_currentUserIdKey, newId);
      return newId;
    }
    return userId;
  }

  Future<LeaderboardUser> _getCurrentUser() async {
    final userId = await _getCurrentUserId();
    return LeaderboardUser(
      id: userId,
      name: 'You',
      streak: 0,
      rank: 1,
      isMe: true,
      totalPoints: 0,
    );
  }
}
