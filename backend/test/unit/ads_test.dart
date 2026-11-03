import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/ads/domain/ad_config.dart';

void main() {
  group('Ad Domain Tests', () {
    test('AdConfig serialization', () {
      const config = AdConfig(
        bannerEnabled: true,
        interstitialEnabled: true,
        rewardedEnabled: true,
        interstitialCooldownSeconds: 60,
        remainingDailyRewardedAds: 8,
        rewardDiamondAmount: 5,
      );

      final json = config.toJson();
      expect(json['bannerEnabled'], isTrue);
      expect(json['remainingDailyRewardedAds'], equals(8));
      expect(json['rewardDiamondAmount'], equals(5));
    });
  });
}
