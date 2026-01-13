import '../../domain/entities/reward.dart';

class RewardModel extends Reward {
  RewardModel({
    required super.id,
    required super.title,
    required super.cost,
    required super.type,
  });

  factory RewardModel.fromJson(Map<String, dynamic> json) {
    return RewardModel(
      id: json['id'],
      title: json['title'],
      cost: json['cost'],
      type: RewardType.values.firstWhere(
            (e) => e.toString() == json['type'],
        orElse: () => RewardType.physical,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'cost': cost,
      'type': type.toString(),
    };
  }
}
