import 'package:uuid/uuid.dart';

enum RewardType { physical, digital, timeBased }

class Reward {
  final String id;
  final String title;
  final int cost;
  final RewardType type;
  final String iconData; // Emoji character or Material Icon name

  Reward({
    required this.id,
    required this.title,
    required this.cost,
    required this.type,
    this.iconData = 'card_giftcard', // Default icon
  });

  factory Reward.create({
    required String title,
    required int cost,
    RewardType type = RewardType.physical,
    String iconData = 'card_giftcard',
  }) {
    return Reward(
      id: const Uuid().v4(),
      title: title,
      cost: cost,
      type: type,
      iconData: iconData,
    );
  }

  /// Create copy with optional updates
  Reward copyWith({
    String? id,
    String? title,
    int? cost,
    RewardType? type,
    String? iconData,
  }) {
    return Reward(
      id: id ?? this.id,
      title: title ?? this.title,
      cost: cost ?? this.cost,
      type: type ?? this.type,
      iconData: iconData ?? this.iconData,
    );
  }
}
