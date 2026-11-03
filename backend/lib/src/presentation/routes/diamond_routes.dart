import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/diamonds/application/diamond_service.dart';
import '../../features/diamonds/domain/diamond_wallet.dart';

Handler createDiamondRoutes(DiamondService diamondService) {
  final router = Router();

  router.get('/balance', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final wallet = await diamondService.getBalance(user.uid);
    return jsonResponse(wallet.toJson());
  });

  router.get('/ledger', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final limitParam = request.url.queryParameters['limit'];
    final limit = limitParam != null ? (int.tryParse(limitParam) ?? 50) : 50;
    final entries = await diamondService.getLedger(user.uid, limit: limit);
    return jsonResponse({'entries': entries.map((e) => e.toJson()).toList()});
  });

  router.post('/spend', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final amount = (json['amount'] as num?)?.toInt();
    if (amount == null || amount <= 0) {
      throw const ValidationException('Geçerli bir harcama miktarı belirtilmelidir.');
    }
    final rawType = json['type'] as String?;
    final type = DiamondTransactionType.parse(rawType);
    final description = (json['description'] as String?) ?? 'Elmas harcaması';
    final referenceId = json['referenceId'] as String?;

    final wallet = await diamondService.spend(
      userId: user.uid,
      amount: amount,
      type: type,
      description: description,
      referenceId: referenceId,
    );
    return jsonResponse(wallet.toJson());
  });

  router.post('/reward', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final amount = (json['amount'] as num?)?.toInt();
    if (amount == null || amount <= 0) {
      throw const ValidationException('Geçerli bir ödül miktarı belirtilmelidir.');
    }
    final rawType = json['type'] as String?;
    final type = DiamondTransactionType.parse(rawType);
    final description = (json['description'] as String?) ?? 'Kazanılan ödül elması';
    final referenceId = json['referenceId'] as String?;

    final wallet = await diamondService.reward(
      userId: user.uid,
      amount: amount,
      type: type,
      description: description,
      referenceId: referenceId,
    );
    return jsonResponse(wallet.toJson());
  });

  return router.call;
}
