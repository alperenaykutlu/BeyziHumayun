import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/eggs/domain/egg_catalog.dart';
import 'package:pinyata_backend/src/features/eggs/domain/egg_progress.dart';

void main() {
  group('Egg Domain Tests', () {
    test('Egg types have correct order values', () {
      expect(EggType.ornitorenk.valueOrder, equals(1));
      expect(EggType.dragon.valueOrder, equals(2));
      expect(EggType.pterozor.valueOrder, equals(3));
      expect(EggType.tyrannosaurus.valueOrder, equals(4));
      expect(EggType.elephantBird.valueOrder, equals(5));
      expect(EggType.anka.valueOrder, equals(6));
      expect(EggType.ebabil.valueOrder, equals(7));
    });

    test('EggDifficulty has 6 tiers', () {
      expect(EggDifficulty.values.length, equals(6));
      expect(EggDifficulty.bronze.level, equals(1));
      expect(EggDifficulty.yekta.level, equals(6));
    });

    test('EggProgress canCrack when tapCount >= tapRequirement', () {
      final progress = EggProgress(
        userId: 'user_1',
        currentEggId: 'egg_1',
        eggTypeId: EggType.ornitorenk.id,
        difficultyId: EggDifficulty.bronze.id,
        tapCount: 50,
        tapRequirement: 50,
        currentCrackStage: 3,
        crackStages: const [15, 30, 45],
        isBroken: false,
        totalEggsBroken: 0,
        currentCycleEggCount: 0,
        cycleNumber: 1,
        currentProvinceId: 1,
        updatedAt: DateTime.now().toUtc(),
      );

      expect(progress.canCrack, isTrue);
    });
  });
}
