import '../domain/ad_config.dart';
import '../domain/repositories/ad_repository.dart';

final class AdService {
  const AdService(this._repository);

  final AdRepository _repository;

  Future<AdConfig> getConfig(String userId) => _repository.getAdConfig(userId);

  Future<bool> verifyAndReward({
    required String userId,
    required String transactionId,
    int rewardAmount = 5,
  }) {
    return _repository.verifyAndReward(
      userId: userId,
      adNetworkTransactionId: transactionId,
      rewardAmount: rewardAmount,
    );
  }
}
