import '../ad_config.dart';

abstract interface class AdRepository {
  Future<AdConfig> getAdConfig(String userId);
  Future<bool> verifyAndReward({
    required String userId,
    required String adNetworkTransactionId,
    required int rewardAmount,
  });
}
