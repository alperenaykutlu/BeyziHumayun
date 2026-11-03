import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/ads/application/ad_service.dart';

Handler createAdRoutes(AdService adService) {
  final router = Router();

  router.get('/config', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final config = await adService.getConfig(user.uid);
    return jsonResponse(config.toJson());
  });

  router.post('/reward/verify', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final transactionId = json['transactionId'] as String?;
    if (transactionId == null || transactionId.isEmpty) {
      throw const ValidationException('transactionId zorunludur.');
    }
    final rewardAmount = (json['rewardAmount'] as num?)?.toInt() ?? 5;

    final success = await adService.verifyAndReward(
      userId: user.uid,
      transactionId: transactionId,
      rewardAmount: rewardAmount,
    );
    return jsonResponse({'success': success, 'rewardedDiamonds': rewardAmount});
  });

  return router.call;
}
