enum RewardType {
  toyAreaUnlock('toy_area_unlock_10_eggs'),
  freeToy('free_toy_100_eggs');

  const RewardType(this.value);
  final String value;

  static RewardType parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return RewardType.toyAreaUnlock;
  }
}

enum RewardClaimStatus {
  available('available'),
  claimed('claimed'),
  fulfilled('fulfilled');

  const RewardClaimStatus(this.value);
  final String value;

  static RewardClaimStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return RewardClaimStatus.available;
  }
}

final class RewardEligibility {
  const RewardEligibility({
    required this.userId,
    required this.totalEggsBroken,
    required this.earnedAreaUnlocks,
    required this.claimedAreaUnlocks,
    required this.availableAreaUnlocks,
    required this.earnedFreeToys,
    required this.claimedFreeToys,
    required this.availableFreeToys,
  });

  final String userId;
  final int totalEggsBroken;
  final int earnedAreaUnlocks;
  final int claimedAreaUnlocks;
  final int availableAreaUnlocks;
  final int earnedFreeToys;
  final int claimedFreeToys;
  final int availableFreeToys;

  Map<String, Object?> toJson() => {
        'userId': userId,
        'totalEggsBroken': totalEggsBroken,
        'earnedAreaUnlocks': earnedAreaUnlocks,
        'claimedAreaUnlocks': claimedAreaUnlocks,
        'availableAreaUnlocks': availableAreaUnlocks,
        'earnedFreeToys': earnedFreeToys,
        'claimedFreeToys': claimedFreeToys,
        'availableFreeToys': availableFreeToys,
      };
}

final class RewardClaim {
  const RewardClaim({
    required this.id,
    required this.userId,
    required this.rewardType,
    required this.milestone,
    required this.status,
    required this.claimedAt,
    this.targetId, // Alan ID veya Oyuncak ID
  });

  final String id;
  final String userId;
  final RewardType rewardType;
  final int milestone;
  final RewardClaimStatus status;
  final DateTime claimedAt;
  final String? targetId;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'rewardType': rewardType.value,
        'milestone': milestone,
        'status': status.value,
        'claimedAt': claimedAt.toIso8601String(),
        if (targetId != null) 'targetId': targetId,
      };
}
