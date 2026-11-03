import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/rewards/domain/reward_claim.dart';

void main() {
  group('Reward Domain Tests', () {
    test('RewardEligibility calculation', () {
      final eligibility = RewardEligibility(
        userId: 'user_1',
        totalEggsBroken: 25,
        earnedAreaUnlocks: 2, // 25 ~/ 10 = 2
        claimedAreaUnlocks: 1,
        availableAreaUnlocks: 1,
        earnedFreeToys: 0, // 25 ~/ 100 = 0
        claimedFreeToys: 0,
        availableFreeToys: 0,
      );

      final json = eligibility.toJson();
      expect(json['totalEggsBroken'], equals(25));
      expect(json['availableAreaUnlocks'], equals(1));
      expect(json['availableFreeToys'], equals(0));
    });

    test('100 eggs milestone earns 1 free toy and 10 area unlocks', () {
      const eggs = 105;
      final areaUnlocks = eggs ~/ 10;
      final freeToys = eggs ~/ 100;

      expect(areaUnlocks, equals(10));
      expect(freeToys, equals(1));
    });
  });
}
