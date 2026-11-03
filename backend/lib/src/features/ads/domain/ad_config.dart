final class AdConfig {
  const AdConfig({
    required this.bannerEnabled,
    required this.interstitialEnabled,
    required this.rewardedEnabled,
    required this.interstitialCooldownSeconds,
    required this.remainingDailyRewardedAds,
    required this.rewardDiamondAmount,
  });

  final bool bannerEnabled;
  final bool interstitialEnabled;
  final bool rewardedEnabled;
  final int interstitialCooldownSeconds;
  final int remainingDailyRewardedAds;
  final int rewardDiamondAmount;

  Map<String, Object?> toJson() => {
        'bannerEnabled': bannerEnabled,
        'interstitialEnabled': interstitialEnabled,
        'rewardedEnabled': rewardedEnabled,
        'interstitialCooldownSeconds': interstitialCooldownSeconds,
        'remainingDailyRewardedAds': remainingDailyRewardedAds,
        'rewardDiamondAmount': rewardDiamondAmount,
      };
}
