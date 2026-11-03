import '../domain/repositories/subscription_repository.dart';
import '../domain/subscription.dart';

final class SubscriptionService {
  const SubscriptionService(this._repository);

  final SubscriptionRepository _repository;

  Future<UserSubscription?> getMySubscription(String userId) =>
      _repository.getSubscription(userId);

  Future<UserSubscription> verifyAndActivate({
    required String userId,
    required SubscriptionTier tier,
    required String provider,
    required String purchaseToken,
  }) {
    // Burada Google Play / Apple Server API doğrulaması yapılır
    return _repository.activateOrRenew(
      userId: userId,
      tier: tier,
      provider: provider,
      purchaseToken: purchaseToken,
    );
  }

  Future<UserSubscription> restorePurchase({
    required String userId,
    required String provider,
    required String purchaseToken,
  }) {
    // Satın alım restore edildiğinde varsayılan aylık tier ile yenilenir
    return _repository.activateOrRenew(
      userId: userId,
      tier: SubscriptionTier.monthly,
      provider: provider,
      purchaseToken: purchaseToken,
    );
  }

  Future<UserSubscription> cancelSubscription(String userId) =>
      _repository.cancel(userId);
}
