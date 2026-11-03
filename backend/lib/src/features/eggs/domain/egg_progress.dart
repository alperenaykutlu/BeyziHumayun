import 'egg_catalog.dart';

final class EggProgress {
  const EggProgress({
    required this.userId,
    required this.currentEggId,
    required this.eggTypeId,
    required this.difficultyId,
    required this.tapCount,
    required this.tapRequirement,
    required this.currentCrackStage,
    required this.crackStages,
    required this.isBroken,
    required this.totalEggsBroken,
    required this.currentCycleEggCount,
    required this.cycleNumber,
    required this.currentProvinceId,
    required this.updatedAt,
  });

  final String userId;
  final String currentEggId;
  final String eggTypeId;
  final String difficultyId;
  final int tapCount;
  final int tapRequirement;
  final int currentCrackStage;
  final List<int> crackStages;
  final bool isBroken;
  final int totalEggsBroken;
  final int currentCycleEggCount; // 1 to 100
  final int cycleNumber;
  final int currentProvinceId; // 1 to 81
  final DateTime updatedAt;

  bool get canCrack => tapCount >= tapRequirement;

  Map<String, Object?> toJson() => {
        'userId': userId,
        'currentEggId': currentEggId,
        'eggTypeId': eggTypeId,
        'difficultyId': difficultyId,
        'tapCount': tapCount,
        'tapRequirement': tapRequirement,
        'currentCrackStage': currentCrackStage,
        'crackStages': crackStages,
        'isBroken': isBroken,
        'totalEggsBroken': totalEggsBroken,
        'currentCycleEggCount': currentCycleEggCount,
        'cycleNumber': cycleNumber,
        'currentProvinceId': currentProvinceId,
        'updatedAt': updatedAt.toIso8601String(),
      };
}

final class ProvinceCollection {
  const ProvinceCollection({
    required this.provinceId,
    required this.provinceName,
    required this.plateCode,
    required this.region,
    required this.targetEggs,
    required this.completedEggs,
    required this.isCompleted,
  });

  final int provinceId;
  final String provinceName;
  final String plateCode;
  final String region;
  final int targetEggs;
  final int completedEggs;
  final bool isCompleted;

  Map<String, Object?> toJson() => {
        'provinceId': provinceId,
        'provinceName': provinceName,
        'plateCode': plateCode,
        'region': region,
        'targetEggs': targetEggs,
        'completedEggs': completedEggs,
        'isCompleted': isCompleted,
      };
}
