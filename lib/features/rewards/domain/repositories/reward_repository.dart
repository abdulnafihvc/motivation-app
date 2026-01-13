import '../entities/reward.dart';

abstract class RewardRepository {
  Future<List<Reward>> getRewards();
  Future<void> addReward(Reward reward);
  Future<void> deleteReward(String id);
}
