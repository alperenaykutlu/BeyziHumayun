enum SubscriptionTier {
  monthly('monthly', 30),
  yearly('yearly', 365);

  const SubscriptionTier(this.value, this.days);
  final String value;
  final int days;

  static SubscriptionTier parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return SubscriptionTier.monthly;
  }
}

enum SubscriptionStatus {
  active('active'),
  gracePeriod('grace_period'),
  cancelled('cancelled'),
  expired('expired');

  const SubscriptionStatus(this.value);
  final String value;

  static SubscriptionStatus parse(Object? value) {
    for (final item in values) {
      if (item.value == value || item.name == value) return item;
    }
    return SubscriptionStatus.expired;
  }
}

final class UserSubscription {
  const UserSubscription({
    required this.userId,
    required this.tier,
    required this.status,
    required this.startsAt,
    required this.expiresAt,
    required this.autoRenewing,
    required this.provider,
    this.originalPurchaseToken,
  });

  final String userId;
  final SubscriptionTier tier;
  final SubscriptionStatus status;
  final DateTime startsAt;
  final DateTime expiresAt;
  final bool autoRenewing;
  final String provider; // 'google_play', 'apple_iap'
  final String? originalPurchaseToken;

  bool get isPremium =>
      (status == SubscriptionStatus.active ||
          status == SubscriptionStatus.gracePeriod) &&
      expiresAt.isAfter(DateTime.now().toUtc());

  Map<String, Object?> toJson() => {
        'userId': userId,
        'tier': tier.value,
        'status': status.value,
        'isPremium': isPremium,
        'startsAt': startsAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'autoRenewing': autoRenewing,
        'provider': provider,
      };
}
