import 'dart:math';
import 'package:flutter/material.dart';
import '../../../points/presentation/providers/points_provider.dart';
import '../../domain/entities/reward.dart';
import '../../domain/repositories/reward_repository.dart';

class RewardProvider extends ChangeNotifier {
  final RewardRepository repository;
  final PointsProvider pointsProvider;
  List<Reward> _rewards = [];
  bool _isLoading = false;

  RewardProvider({
    required this.repository,
    required this.pointsProvider,
  }) {
    loadRewards();
  }

  List<Reward> get rewards => _rewards;
  bool get isLoading => _isLoading;

  Future<void> loadRewards() async {
    _isLoading = true;
    notifyListeners();
    _rewards = await repository.getRewards();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReward(String title, int cost) async {
    final newReward = Reward.create(title: title, cost: cost);
    await repository.addReward(newReward);
    _rewards.add(newReward);
    notifyListeners();
  }

  Future<void> deleteReward(String id) async {
    await repository.deleteReward(id);
    _rewards.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<String?> claimReward(Reward reward) async {
    if (pointsProvider.points >= reward.cost) {
      final success = await pointsProvider.spendPoints(reward.cost);
      if (success) {
        return _getRandomMotivationalMessage();
      }
    }
    return null; // Not enough points
  }

  String _getRandomMotivationalMessage() {
    final messages = [
      "You earned it! Enjoy!",
      "Great job! Keep the streak alive.",
      "Well deserved. Now back to work!",
      "Treat yourself, you're doing great.",
      "Victory tastes sweet!",
    ];
    return messages[Random().nextInt(messages.length)];
  }
}
