import 'package:uuid/uuid.dart';

enum RewardType { physical, digital, timeBased }

class Reward {
  final String id;
  final String title;
  final int cost;
  final RewardType type;

  Reward({
    required this.id,
    required this.title,
    required this.cost,
    required this.type,
  });

  factory Reward.create({
    required String title,
    required int cost,
    RewardType type = RewardType.physical,
  }) {
    return Reward(
      id: const Uuid().v4(),
      title: title,
      cost: cost,
      type: type,
    );
  }
}
