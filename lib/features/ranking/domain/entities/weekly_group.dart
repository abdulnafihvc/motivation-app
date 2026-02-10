import 'package:cloud_firestore/cloud_firestore.dart';

/// Participant in a weekly group
class WeeklyGroupParticipant {
  final String userId;
  final DateTime joinedAt;

  WeeklyGroupParticipant({
    required this.userId,
    required this.joinedAt,
  });

  factory WeeklyGroupParticipant.fromMap(Map<String, dynamic> data) {
    return WeeklyGroupParticipant(
      userId: data['userId'] ?? '',
      joinedAt: (data['joinedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }
}

/// Final ranking for a user in a weekly group
class WeeklyGroupRanking {
  final String userId;
  final int rank; // 1-100
  final int coinsEarned; // During this week
  final int currentStreak; // At time of ranking
  final bool promoted; // Top 3 (including ties)

  WeeklyGroupRanking({
    required this.userId,
    required this.rank,
    required this.coinsEarned,
    required this.currentStreak,
    required this.promoted,
  });

  factory WeeklyGroupRanking.fromMap(Map<String, dynamic> data) {
    return WeeklyGroupRanking(
      userId: data['userId'] ?? '',
      rank: data['rank'] ?? 0,
      coinsEarned: data['coinsEarned'] ?? 0,
      currentStreak: data['currentStreak'] ?? 0,
      promoted: data['promoted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'rank': rank,
      'coinsEarned': coinsEarned,
      'currentStreak': currentStreak,
      'promoted': promoted,
    };
  }
}

/// Weekly group entity (exactly 100 users, 7 days)
class WeeklyGroup {
  final String groupId;
  final String seasonId;
  final int weekNumber; // 1-12 (within 90-day season)
  final DateTime startDate; // Monday 00:00
  final DateTime endDate; // Sunday 23:59 (7 days later)
  final String status; // "active" | "completed"
  final List<WeeklyGroupParticipant> participants; // Max 100 users
  final List<WeeklyGroupRanking>? finalRankings; // Calculated at end of week
  final DateTime createdAt;

  WeeklyGroup({
    required this.groupId,
    required this.seasonId,
    required this.weekNumber,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.participants,
    this.finalRankings,
    required this.createdAt,
  });

  /// Create from Firestore document
  factory WeeklyGroup.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final participantsList = (data['participants'] as List<dynamic>?)
            ?.map((p) =>
                WeeklyGroupParticipant.fromMap(p as Map<String, dynamic>))
            .toList() ??
        [];

    final rankingsList = (data['finalRankings'] as List<dynamic>?)
        ?.map((r) => WeeklyGroupRanking.fromMap(r as Map<String, dynamic>))
        .toList();

    return WeeklyGroup(
      groupId: doc.id,
      seasonId: data['seasonId'] ?? '',
      weekNumber: data['weekNumber'] ?? 1,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      status: data['status'] ?? 'active',
      participants: participantsList,
      finalRankings: rankingsList,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'seasonId': seasonId,
      'weekNumber': weekNumber,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status,
      'participants': participants.map((p) => p.toMap()).toList(),
      'finalRankings': finalRankings?.map((r) => r.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  WeeklyGroup copyWith({
    String? groupId,
    String? seasonId,
    int? weekNumber,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    List<WeeklyGroupParticipant>? participants,
    List<WeeklyGroupRanking>? finalRankings,
    DateTime? createdAt,
  }) {
    return WeeklyGroup(
      groupId: groupId ?? this.groupId,
      seasonId: seasonId ?? this.seasonId,
      weekNumber: weekNumber ?? this.weekNumber,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      finalRankings: finalRankings ?? this.finalRankings,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
