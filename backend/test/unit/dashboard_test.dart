import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/diamonds/domain/diamond_wallet.dart';
import 'package:pinyata_backend/src/features/eggs/domain/egg_progress.dart';
import 'package:pinyata_backend/src/features/players/domain/player_dashboard.dart';
import 'package:pinyata_backend/src/features/players/domain/player_profile.dart';
import 'package:pinyata_backend/src/features/rewards/domain/reward_claim.dart';

void main() {
  group('Player Dashboard Tests', () {
    test('PlayerDashboard correctly aggregates read-models', () {
      final now = DateTime.now().toUtc();
      final dashboard = PlayerDashboard(
        profile: PlayerProfile(
          uid: 'user_1',
          displayName: 'Alperen',
          ageGroup: PlayerAgeGroup.primary,
          toyPreferences: ['Arabalar'],
          createdAt: now,
          updatedAt: now,
        ),
        wallet: DiamondWallet(
          userId: 'user_1',
          balance: 50,
          updatedAt: now,
          version: 2,
        ),
        eggProgress: EggProgress(
          userId: 'user_1',
          currentEggId: 'egg_2',
          eggTypeId: 'dragon',
          difficultyId: 'gumus',
          tapCount: 20,
          tapRequirement: 80,
          currentCrackStage: 1,
          crackStages: const [20, 40, 60],
          isBroken: false,
          totalEggsBroken: 1,
          currentCycleEggCount: 1,
          cycleNumber: 1,
          currentProvinceId: 2,
          updatedAt: now,
        ),
        rewardEligibility: const RewardEligibility(
          userId: 'user_1',
          totalEggsBroken: 1,
          earnedAreaUnlocks: 0,
          claimedAreaUnlocks: 0,
          availableAreaUnlocks: 0,
          earnedFreeToys: 0,
          claimedFreeToys: 0,
          availableFreeToys: 0,
        ),
        unreadNotificationCount: 3,
        activeOrderCount: 1,
      );

      final json = dashboard.toJson();
      expect((json['profile'] as Map)['displayName'], equals('Alperen'));
      expect((json['wallet'] as Map)['balance'], equals(50));
      expect(json['unreadNotificationCount'], equals(3));
      expect(json['activeOrderCount'], equals(1));
    });
  });
}
