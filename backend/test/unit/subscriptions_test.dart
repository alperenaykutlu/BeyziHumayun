import 'package:test/test.dart';
import 'package:pinyata_backend/src/features/subscriptions/domain/subscription.dart';

void main() {
  group('Subscription Domain Tests', () {
    test('UserSubscription isPremium check for active valid date', () {
      final now = DateTime.now().toUtc();
      final sub = UserSubscription(
        userId: 'user_1',
        tier: SubscriptionTier.monthly,
        status: SubscriptionStatus.active,
        startsAt: now.subtract(const Duration(days: 5)),
        expiresAt: now.add(const Duration(days: 25)),
        autoRenewing: true,
        provider: 'google_play',
      );

      expect(sub.isPremium, isTrue);
    });

    test('UserSubscription isPremium is false when expired', () {
      final now = DateTime.now().toUtc();
      final sub = UserSubscription(
        userId: 'user_1',
        tier: SubscriptionTier.monthly,
        status: SubscriptionStatus.expired,
        startsAt: now.subtract(const Duration(days: 40)),
        expiresAt: now.subtract(const Duration(days: 10)),
        autoRenewing: false,
        provider: 'google_play',
      );

      expect(sub.isPremium, isFalse);
    });
  });
}
