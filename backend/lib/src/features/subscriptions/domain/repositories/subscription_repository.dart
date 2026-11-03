import '../subscription.dart';

abstract interface class SubscriptionRepository {
  Future<UserSubscription?> getSubscription(String userId);
  Future<UserSubscription> activateOrRenew({
    required String userId,
    required SubscriptionTier tier,
    required String provider,
    required String purchaseToken,
    Duration? duration,
  });
  Future<UserSubscription> cancel(String userId);
}
