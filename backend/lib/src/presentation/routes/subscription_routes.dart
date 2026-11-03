import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/subscriptions/application/subscription_service.dart';
import '../../features/subscriptions/domain/subscription.dart';

Handler createSubscriptionRoutes(SubscriptionService subscriptionService) {
  final router = Router();

  router.get('/me', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final sub = await subscriptionService.getMySubscription(user.uid);
    if (sub == null) {
      return jsonResponse({
        'isPremium': false,
        'status': 'none',
      });
    }
    return jsonResponse(sub.toJson());
  });

  router.post('/verify', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final tier = SubscriptionTier.parse(json['tier']);
    final provider = (json['provider'] as String?) ?? 'google_play';
    final token = json['purchaseToken'] as String?;

    if (token == null || token.isEmpty) {
      throw const ValidationException('purchaseToken zorunludur.');
    }

    final sub = await subscriptionService.verifyAndActivate(
      userId: user.uid,
      tier: tier,
      provider: provider,
      purchaseToken: token,
    );
    return jsonResponse(sub.toJson());
  });

  router.post('/restore', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final provider = (json['provider'] as String?) ?? 'google_play';
    final token = json['purchaseToken'] as String?;

    if (token == null || token.isEmpty) {
      throw const ValidationException('purchaseToken zorunludur.');
    }

    final sub = await subscriptionService.restorePurchase(
      userId: user.uid,
      provider: provider,
      purchaseToken: token,
    );
    return jsonResponse(sub.toJson());
  });

  router.post('/cancel', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final sub = await subscriptionService.cancelSubscription(user.uid);
    return jsonResponse(sub.toJson());
  });

  return router.call;
}
