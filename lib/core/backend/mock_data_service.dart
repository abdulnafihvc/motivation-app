import 'dart:math';
import 'package:faker/faker.dart';
import '../../features/profile/domain/entities/user_profile.dart';
import '../../features/seasons/domain/entities/season.dart';
import '../../features/seasons/domain/entities/season_history.dart';
import '../../features/ranking/domain/entities/weekly_group.dart';
import '../../features/ranking/domain/entities/builder_path_level.dart';

/// Mock data service for UI development without real Firebase
class MockDataService {
  static final MockDataService _instance = MockDataService._();
  static MockDataService get instance => _instance;

  final _faker = Faker();
  final _random = Random();

  MockDataService._();

  /// Generate a fake current user
  UserProfile getFakeCurrentUser() {
    final now = DateTime.now();
    return UserProfile(
      userId: 'mock-user-123',
      username: 'YourUsername',
      email: 'you@example.com',
      avatarUrl: null,
      statusMessage: 'Building my best self 💪',
      createdAt: now.subtract(const Duration(days: 45)),
      currentSeasonId: 'season-1',
      builderPathLevel: 4, // Routine
      currentStreak: 7,
      totalActiveDays: 35,
      weeklyGroupId: 'group-week-1',
      weeklyRank: 12,
      weeklyCoins: 450,
      weeklyStartDate: now.subtract(const Duration(days: 3)),
      highestSeasonLevel: 5, // Stability
      highestSeasonName: 'Season 1: Spring Awakening',
      lifetimeCoins: 2850,
      blockedUsers: [],
      followedUsers: ['user-2', 'user-5', 'user-8'],
      lastActiveAt: now,
      deviceTokens: [],
    );
  }

  /// Generate fake leaderboard users (100 users)
  List<UserProfile> getFakeLeaderboardUsers() {
    final now = DateTime.now();
    final users = <UserProfile>[];

    // Generate 100 fake users
    for (int i = 0; i < 100; i++) {
      final weeklyCoins = _random.nextInt(700) + 100; // 100-800 coins
      final streak = _random.nextInt(30); // 0-30 days
      final level = _random.nextInt(8) + 1; // 1-8

      users.add(UserProfile(
        userId: 'user-$i',
        username: _faker.person.firstName(),
        email: _faker.internet.email(),
        avatarUrl: null,
        statusMessage: '',
        createdAt: now.subtract(Duration(days: 30 + i)),
        currentSeasonId: 'season-1',
        builderPathLevel: level,
        currentStreak: streak,
        totalActiveDays: 20 + i,
        weeklyGroupId: 'group-week-1',
        weeklyRank: i + 1,
        weeklyCoins: weeklyCoins,
        weeklyStartDate: now.subtract(const Duration(days: 3)),
        highestSeasonLevel: level + _random.nextInt(2),
        highestSeasonName: 'Season 1: Spring Awakening',
        lifetimeCoins: 1000 + _random.nextInt(5000),
        blockedUsers: [],
        followedUsers: [],
        lastActiveAt: now.subtract(Duration(hours: _random.nextInt(48))),
        deviceTokens: [],
      ));
    }

    // Sort by coins (descending), then by streak
    users.sort((a, b) {
      if (a.weeklyCoins != b.weeklyCoins) {
        return b.weeklyCoins.compareTo(a.weeklyCoins);
      }
      return b.currentStreak.compareTo(a.currentStreak);
    });

    // Assign ranks
    for (int i = 0; i < users.length; i++) {
      users[i] = users[i].copyWith(weeklyRank: i + 1);
    }

    // Replace user #12 with current user
    users[11] = getFakeCurrentUser().copyWith(weeklyRank: 12);

    return users;
  }

  /// Generate fake current season
  Season getFakeCurrentSeason() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 25));
    final endDate = startDate.add(const Duration(days: 90));

    return Season(
      seasonId: 'season-1',
      seasonNumber: 1,
      seasonName: 'Season 1: Spring Awakening',
      startDate: startDate,
      endDate: endDate,
      duration: 90,
      status: 'active',
      totalParticipants: 5420,
      createdAt: startDate,
    );
  }

  /// Generate fake season history
  List<SeasonHistory> getFakeSeasonHistory() {
    final now = DateTime.now();
    return [
      SeasonHistory(
        recordId: 'history-1',
        userId: 'mock-user-123',
        seasonId: 'season-0',
        seasonName: 'Season 0: Beta Launch',
        seasonNumber: 0,
        highestBuilderPathLevel: 3,
        totalCoinsEarned: 1850,
        totalActiveDays: 24,
        finalRank: 45,
        joinedAt: now.subtract(const Duration(days: 120)),
        seasonEndedAt: now.subtract(const Duration(days: 30)),
      ),
    ];
  }

  /// Generate fake weekly group
  WeeklyGroup getFakeWeeklyGroup() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 3));
    final endDate = startDate.add(const Duration(days: 7));

    final participants = List.generate(
      100,
      (i) => WeeklyGroupParticipant(
        userId: 'user-$i',
        joinedAt: startDate,
      ),
    );

    return WeeklyGroup(
      groupId: 'group-week-1',
      seasonId: 'season-1',
      weekNumber: 4,
      startDate: startDate,
      endDate: endDate,
      status: 'active',
      participants: participants,
      finalRankings: null, // Not completed yet
      createdAt: startDate,
    );
  }

  /// Get Builder Path level info
  String getBuilderPathName(int level) {
    return BuilderPathLevel.fromLevel(level).name;
  }

  String getBuilderPathIcon(int level) {
    return BuilderPathLevel.fromLevel(level).icon;
  }

  String getBuilderPathDescription(int level) {
    return BuilderPathLevel.fromLevel(level).description;
  }

  /// Calculate days remaining in season
  int getDaysRemainingInSeason() {
    final season = getFakeCurrentSeason();
    final now = DateTime.now();
    final difference = season.endDate.difference(now);
    return difference.inDays;
  }

  /// Get countdown text
  String getSeasonCountdownText() {
    final days = getDaysRemainingInSeason();
    if (days == 0) return 'Ends today';
    if (days == 1) return 'Ends tomorrow';
    return 'Ends in $days days';
  }
}
