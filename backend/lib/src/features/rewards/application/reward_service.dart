import '../domain/repositories/reward_repository.dart';
import '../domain/reward_claim.dart';

final class RewardService {
  const RewardService(this._repository);

  final RewardRepository _repository;

  Future<RewardEligibility> validate(String userId) {
    return _repository.getEligibility(userId);
  }

  Future<List<RewardClaim>> getClaims(String userId) {
    return _repository.getClaims(userId);
  }

  Future<RewardClaim> claim({
    required String userId,
    required RewardType type,
    String? targetId,
  }) {
    return _repository.claimReward(
      userId: userId,
      type: type,
      targetId: targetId,
    );
  }
}
