import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/rewards/application/reward_service.dart';
import '../../features/rewards/domain/reward_claim.dart';

Handler createRewardRoutes(RewardService rewardService) {
  final router = Router();

  router.get('/claims', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final claims = await rewardService.getClaims(user.uid);
    return jsonResponse({'claims': claims.map((c) => c.toJson()).toList()});
  });

  router.post('/validate', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final eligibility = await rewardService.validate(user.uid);
    return jsonResponse(eligibility.toJson());
  });

  router.post('/claim', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final rawType = json['rewardType'] as String?;
    if (rawType == null) throw const ValidationException('rewardType zorunludur.');
    final type = RewardType.parse(rawType);
    final targetId = json['targetId'] as String?;

    final claim = await rewardService.claim(
      userId: user.uid,
      type: type,
      targetId: targetId,
    );
    return jsonResponse(claim.toJson(), statusCode: 201);
  });

  return router.call;
}
