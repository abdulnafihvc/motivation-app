import 'package:flutter/material.dart';
import '../../domain/entities/leaderboard_user.dart';
import '../../domain/repositories/leaderboard_repository.dart';
import '../../../habits/presentation/providers/habit_provider.dart';
import '../../../points/presentation/providers/points_provider.dart';

class LeaderboardProvider extends ChangeNotifier {
  final LeaderboardRepository repository;
  final HabitProvider habitProvider;
  final PointsProvider pointsProvider;

  List<LeaderboardUser> _users = [];
  bool _isLoading = false;
  String? _error;

  LeaderboardProvider({
    required this.repository,
    required this.habitProvider,
    required this.pointsProvider,
  }) {
    _initialize();
  }

  List<LeaderboardUser> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _initialize() async {
    await loadLeaderboard();
    // Listen to habit changes to update user's rank
    habitProvider.addListener(_syncCurrentUserRank);
    pointsProvider.addListener(_syncCurrentUserRank);
  }

  @override
  void dispose() {
    habitProvider.removeListener(_syncCurrentUserRank);
    pointsProvider.removeListener(_syncCurrentUserRank);
    super.dispose();
  }

  Future<void> loadLeaderboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await repository.getLeaderboard();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshLeaderboard() async {
    await loadLeaderboard();
  }

  Future<void> _syncCurrentUserRank() async {
    // Get current user's streak from habit provider
    final currentStreak = _getCurrentStreak();
    final totalPoints = pointsProvider.points;

    try {
      // Get current user ID from repository
      final currentUser = _users.firstWhere(
        (user) => user.isMe,
        orElse: () => LeaderboardUser(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'You',
          streak: 0,
          rank: 0,
          isMe: true,
          totalPoints: 0,
        ),
      );

      await repository.updateUserRank(
        currentUser.id,
        currentStreak,
        totalPoints,
      );
      await loadLeaderboard();
    } catch (e) {
      // Silent fail - don't interrupt user experience
      debugPrint('Error syncing user rank: $e');
    }
  }

  int _getCurrentStreak() {
    // Calculate the maximum streak from all habits
    if (habitProvider.habits.isEmpty) return 0;

    return habitProvider.habits
        .map((habit) => habit.streak)
        .reduce((max, streak) => streak > max ? streak : max);
  }

  Future<void> resetForNewSeason() async {
    try {
      await repository.resetForNewSeason();
      await loadLeaderboard();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  LeaderboardUser? getCurrentUser() {
    try {
      return _users.firstWhere((user) => user.isMe);
    } catch (e) {
      return null;
    }
  }
}
