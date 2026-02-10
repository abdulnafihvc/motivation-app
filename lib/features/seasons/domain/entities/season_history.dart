import 'package:cloud_firestore/cloud_firestore.dart';

/// Season history record for a user's performance in a completed season
class SeasonHistory {
  final String recordId;
  final String userId;
  final String seasonId;
  final String seasonName;
  final int seasonNumber;

  // User's performance in this season
  final int highestBuilderPathLevel; // Peak level achieved (1-8)
  final int totalCoinsEarned; // During this season only
  final int totalActiveDays; // Days active in this season
  final int? finalRank; // Final rank at season end

  // Timestamps
  final DateTime joinedAt;
  final DateTime seasonEndedAt;

  SeasonHistory({
    required this.recordId,
    required this.userId,
    required this.seasonId,
    required this.seasonName,
    required this.seasonNumber,
    required this.highestBuilderPathLevel,
    required this.totalCoinsEarned,
    required this.totalActiveDays,
    this.finalRank,
    required this.joinedAt,
    required this.seasonEndedAt,
  });

  /// Create from Firestore document
  factory SeasonHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SeasonHistory(
      recordId: doc.id,
      userId: data['userId'] ?? '',
      seasonId: data['seasonId'] ?? '',
      seasonName: data['seasonName'] ?? '',
      seasonNumber: data['seasonNumber'] ?? 1,
      highestBuilderPathLevel: data['highestBuilderPathLevel'] ?? 1,
      totalCoinsEarned: data['totalCoinsEarned'] ?? 0,
      totalActiveDays: data['totalActiveDays'] ?? 0,
      finalRank: data['finalRank'],
      joinedAt: (data['joinedAt'] as Timestamp).toDate(),
      seasonEndedAt: (data['seasonEndedAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'seasonId': seasonId,
      'seasonName': seasonName,
      'seasonNumber': seasonNumber,
      'highestBuilderPathLevel': highestBuilderPathLevel,
      'totalCoinsEarned': totalCoinsEarned,
      'totalActiveDays': totalActiveDays,
      'finalRank': finalRank,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'seasonEndedAt': Timestamp.fromDate(seasonEndedAt),
    };
  }

  SeasonHistory copyWith({
    String? recordId,
    String? userId,
    String? seasonId,
    String? seasonName,
    int? seasonNumber,
    int? highestBuilderPathLevel,
    int? totalCoinsEarned,
    int? totalActiveDays,
    int? finalRank,
    DateTime? joinedAt,
    DateTime? seasonEndedAt,
  }) {
    return SeasonHistory(
      recordId: recordId ?? this.recordId,
      userId: userId ?? this.userId,
      seasonId: seasonId ?? this.seasonId,
      seasonName: seasonName ?? this.seasonName,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      highestBuilderPathLevel:
          highestBuilderPathLevel ?? this.highestBuilderPathLevel,
      totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      finalRank: finalRank ?? this.finalRank,
      joinedAt: joinedAt ?? this.joinedAt,
      seasonEndedAt: seasonEndedAt ?? this.seasonEndedAt,
    );
  }
}
