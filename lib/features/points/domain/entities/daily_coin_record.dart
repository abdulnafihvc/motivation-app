import 'package:cloud_firestore/cloud_firestore.dart';

/// Daily coins record entity
class DailyCoinRecord {
  final String recordId;
  final String userId;
  final DateTime date; // Normalized to 00:00
  final int coinsEarned; // 0-100

  // Breakdown
  final int totalHabits;
  final int completedHabits;
  final int missedHabits;
  final double coinPerTask;

  // Context
  final String seasonId;
  final String? weeklyGroupId;
  final DateTime calculatedAt;

  DailyCoinRecord({
    required this.recordId,
    required this.userId,
    required this.date,
    required this.coinsEarned,
    required this.totalHabits,
    required this.completedHabits,
    required this.missedHabits,
    required this.coinPerTask,
    required this.seasonId,
    this.weeklyGroupId,
    required this.calculatedAt,
  });

  /// Create from Firestore document
  factory DailyCoinRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyCoinRecord(
      recordId: doc.id,
      userId: data['userId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      coinsEarned: data['coinsEarned'] ?? 0,
      totalHabits: data['totalHabits'] ?? 0,
      completedHabits: data['completedHabits'] ?? 0,
      missedHabits: data['missedHabits'] ?? 0,
      coinPerTask: (data['coinPerTask'] ?? 0.0).toDouble(),
      seasonId: data['seasonId'] ?? '',
      weeklyGroupId: data['weeklyGroupId'],
      calculatedAt: (data['calculatedAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'coinsEarned': coinsEarned,
      'totalHabits': totalHabits,
      'completedHabits': completedHabits,
      'missedHabits': missedHabits,
      'coinPerTask': coinPerTask,
      'seasonId': seasonId,
      'weeklyGroupId': weeklyGroupId,
      'calculatedAt': Timestamp.fromDate(calculatedAt),
    };
  }
}
