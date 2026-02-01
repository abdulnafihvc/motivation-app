class LeaderboardUser {
  final String id;
  final String name;
  final int streak;
  final int rank;
  final bool isMe;
  final int totalPoints;

  LeaderboardUser({
    required this.id,
    required this.name,
    required this.streak,
    required this.rank,
    required this.isMe,
    required this.totalPoints,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      id: json['id'] as String,
      name: json['name'] as String,
      streak: json['streak'] as int,
      rank: json['rank'] as int,
      isMe: json['isMe'] as bool? ?? false,
      totalPoints: json['totalPoints'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'streak': streak,
      'rank': rank,
      'isMe': isMe,
      'totalPoints': totalPoints,
    };
  }

  LeaderboardUser copyWith({
    String? id,
    String? name,
    int? streak,
    int? rank,
    bool? isMe,
    int? totalPoints,
  }) {
    return LeaderboardUser(
      id: id ?? this.id,
      name: name ?? this.name,
      streak: streak ?? this.streak,
      rank: rank ?? this.rank,
      isMe: isMe ?? this.isMe,
      totalPoints: totalPoints ?? this.totalPoints,
    );
  }
}
