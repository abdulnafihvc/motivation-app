import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile entity (matches Firestore users collection)
class UserProfile {
  final String userId;
  final String username;
  final String email;
  final String? avatarUrl;
  final String statusMessage;
  final DateTime createdAt;

  // Current progress
  final String currentSeasonId;
  final int builderPathLevel; // 1-8 (Foundation → Legacy)
  final int currentStreak; // Days with all habits completed
  final int totalActiveDays; // Lifetime count

  // Ranking data (updated weekly)
  final String? weeklyGroupId;
  final int? weeklyRank; // Rank within group (1-100)
  final int weeklyCoins; // Coins earned this week
  final DateTime? weeklyStartDate;

  // All-time achievements
  final int highestSeasonLevel; // Highest Builder Path ever achieved
  final String highestSeasonName;
  final int lifetimeCoins; // NOT used for ranking

  // Privacy & safety
  final List<String> blockedUsers;
  final List<String> followedUsers;

  // Metadata
  final DateTime lastActiveAt;
  final List<String> deviceTokens;

  UserProfile({
    required this.userId,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.statusMessage = '',
    required this.createdAt,
    required this.currentSeasonId,
    this.builderPathLevel = 1,
    this.currentStreak = 0,
    this.totalActiveDays = 0,
    this.weeklyGroupId,
    this.weeklyRank,
    this.weeklyCoins = 0,
    this.weeklyStartDate,
    this.highestSeasonLevel = 1,
    this.highestSeasonName = '',
    this.lifetimeCoins = 0,
    this.blockedUsers = const [],
    this.followedUsers = const [],
    required this.lastActiveAt,
    this.deviceTokens = const [],
  });

  /// Create from Firestore document
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      userId: doc.id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      avatarUrl: data['avatarUrl'],
      statusMessage: data['statusMessage'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      currentSeasonId: data['currentSeasonId'] ?? '',
      builderPathLevel: data['builderPathLevel'] ?? 1,
      currentStreak: data['currentStreak'] ?? 0,
      totalActiveDays: data['totalActiveDays'] ?? 0,
      weeklyGroupId: data['weeklyGroupId'],
      weeklyRank: data['weeklyRank'],
      weeklyCoins: data['weeklyCoins'] ?? 0,
      weeklyStartDate: data['weeklyStartDate'] != null
          ? (data['weeklyStartDate'] as Timestamp).toDate()
          : null,
      highestSeasonLevel: data['highestSeasonLevel'] ?? 1,
      highestSeasonName: data['highestSeasonName'] ?? '',
      lifetimeCoins: data['lifetimeCoins'] ?? 0,
      blockedUsers: List<String>.from(data['blockedUsers'] ?? []),
      followedUsers: List<String>.from(data['followedUsers'] ?? []),
      lastActiveAt: (data['lastActiveAt'] as Timestamp).toDate(),
      deviceTokens: List<String>.from(data['deviceTokens'] ?? []),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'statusMessage': statusMessage,
      'createdAt': Timestamp.fromDate(createdAt),
      'currentSeasonId': currentSeasonId,
      'builderPathLevel': builderPathLevel,
      'currentStreak': currentStreak,
      'totalActiveDays': totalActiveDays,
      'weeklyGroupId': weeklyGroupId,
      'weeklyRank': weeklyRank,
      'weeklyCoins': weeklyCoins,
      'weeklyStartDate':
          weeklyStartDate != null ? Timestamp.fromDate(weeklyStartDate!) : null,
      'highestSeasonLevel': highestSeasonLevel,
      'highestSeasonName': highestSeasonName,
      'lifetimeCoins': lifetimeCoins,
      'blockedUsers': blockedUsers,
      'followedUsers': followedUsers,
      'lastActiveAt': Timestamp.fromDate(lastActiveAt),
      'deviceTokens': deviceTokens,
    };
  }

  UserProfile copyWith({
    String? userId,
    String? username,
    String? email,
    String? avatarUrl,
    String? statusMessage,
    DateTime? createdAt,
    String? currentSeasonId,
    int? builderPathLevel,
    int? currentStreak,
    int? totalActiveDays,
    String? weeklyGroupId,
    int? weeklyRank,
    int? weeklyCoins,
    DateTime? weeklyStartDate,
    int? highestSeasonLevel,
    String? highestSeasonName,
    int? lifetimeCoins,
    List<String>? blockedUsers,
    List<String>? followedUsers,
    DateTime? lastActiveAt,
    List<String>? deviceTokens,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      statusMessage: statusMessage ?? this.statusMessage,
      createdAt: createdAt ?? this.createdAt,
      currentSeasonId: currentSeasonId ?? this.currentSeasonId,
      builderPathLevel: builderPathLevel ?? this.builderPathLevel,
      currentStreak: currentStreak ?? this.currentStreak,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      weeklyGroupId: weeklyGroupId ?? this.weeklyGroupId,
      weeklyRank: weeklyRank ?? this.weeklyRank,
      weeklyCoins: weeklyCoins ?? this.weeklyCoins,
      weeklyStartDate: weeklyStartDate ?? this.weeklyStartDate,
      highestSeasonLevel: highestSeasonLevel ?? this.highestSeasonLevel,
      highestSeasonName: highestSeasonName ?? this.highestSeasonName,
      lifetimeCoins: lifetimeCoins ?? this.lifetimeCoins,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      followedUsers: followedUsers ?? this.followedUsers,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      deviceTokens: deviceTokens ?? this.deviceTokens,
    );
  }
}
