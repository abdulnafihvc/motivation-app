import 'package:cloud_firestore/cloud_firestore.dart';

/// Season entity representing a 90-day competition period
class Season {
  final String seasonId;
  final int seasonNumber; // Sequential: 1, 2, 3, ...
  final String seasonName; // "Season 1: Spring Awakening"
  final DateTime startDate;
  final DateTime endDate; // startDate + 90 days
  final int duration; // Fixed: 90 days
  final String status; // "active" | "ended"
  final int totalParticipants;
  final DateTime createdAt;

  Season({
    required this.seasonId,
    required this.seasonNumber,
    required this.seasonName,
    required this.startDate,
    required this.endDate,
    required this.duration,
    required this.status,
    required this.totalParticipants,
    required this.createdAt,
  });

  /// Create from Firestore document
  factory Season.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Season(
      seasonId: doc.id,
      seasonNumber: data['seasonNumber'] ?? 1,
      seasonName: data['seasonName'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      duration: data['duration'] ?? 90,
      status: data['status'] ?? 'active',
      totalParticipants: data['totalParticipants'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'seasonNumber': seasonNumber,
      'seasonName': seasonName,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'duration': duration,
      'status': status,
      'totalParticipants': totalParticipants,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Season copyWith({
    String? seasonId,
    int? seasonNumber,
    String? seasonName,
    DateTime? startDate,
    DateTime? endDate,
    int? duration,
    String? status,
    int? totalParticipants,
    DateTime? createdAt,
  }) {
    return Season(
      seasonId: seasonId ?? this.seasonId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      seasonName: seasonName ?? this.seasonName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      totalParticipants: totalParticipants ?? this.totalParticipants,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
