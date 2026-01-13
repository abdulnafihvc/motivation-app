import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/reward.dart';
import '../../domain/repositories/reward_repository.dart';
import '../models/reward_model.dart';

class RewardRepositoryImpl implements RewardRepository {
  final SharedPreferences prefs;
  static const String REWARDS_KEY = 'REWARDS_DATA';

  RewardRepositoryImpl({required this.prefs});

  @override
  Future<void> addReward(Reward reward) async {
    final List<Reward> rewards = await getRewards();
    rewards.add(reward);
    await _saveRewards(rewards);
  }

  @override
  Future<void> deleteReward(String id) async {
    final List<Reward> rewards = await getRewards();
    rewards.removeWhere((r) => r.id == id);
    await _saveRewards(rewards);
  }

  @override
  Future<List<Reward>> getRewards() async {
    final jsonString = prefs.getString(REWARDS_KEY);
    if (jsonString != null) {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((e) => RewardModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> _saveRewards(List<Reward> rewards) async {
    final models = rewards
        .map((e) => RewardModel(
              id: e.id,
              title: e.title,
              cost: e.cost,
              type: e.type,
            ))
        .map((e) => e.toJson())
        .toList();
    await prefs.setString(REWARDS_KEY, jsonEncode(models));
  }
}
