import '../reward_claim.dart';

abstract interface class RewardRepository {
  Future<RewardEligibility> getEligibility(String userId);
  Future<List<RewardClaim>> getClaims(String userId);
  Future<RewardClaim> claimReward({
    required String userId,
    required RewardType type,
    String? targetId,
  });
}
