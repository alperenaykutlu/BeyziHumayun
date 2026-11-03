final class DiamondWallet {
  const DiamondWallet({
    required this.userId,
    required this.balance,
    required this.updatedAt,
    required this.version,
  });

  final String userId;
  final int balance;
  final DateTime updatedAt;
  final int version;

  Map<String, Object?> toJson() => {
        'userId': userId,
        'balance': balance,
        'updatedAt': updatedAt.toIso8601String(),
        'version': version,
      };
}

enum DiamondTransactionType {
  initialGrant('initial_grant'),
  rewardAd('reward_ad_5'),
  puzzleReward('puzzle_reward'),
  inAppPurchase('iap_purchase'),
  retryGame('retry_game_3'),
  toyUnlock('toy_unlock'),
  manualAdjustment('manual_adjustment');

  const DiamondTransactionType(this.value);
  final String value;

  static DiamondTransactionType parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return DiamondTransactionType.manualAdjustment;
  }
}

final class DiamondLedgerEntry {
  const DiamondLedgerEntry({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.description,
    required this.referenceId,
    required this.balanceAfter,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final int amount; // Pozitif artış, negatif harcama
  final DiamondTransactionType type;
  final String description;
  final String? referenceId;
  final int balanceAfter;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'userId': userId,
        'amount': amount,
        'type': type.value,
        'description': description,
        if (referenceId != null) 'referenceId': referenceId,
        'balanceAfter': balanceAfter,
        'createdAt': createdAt.toIso8601String(),
      };
}
