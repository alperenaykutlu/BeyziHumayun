import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/eggs/application/egg_service.dart';
import '../../features/eggs/application/get_egg_catalog.dart';

Handler createEggRoutes({
  required GetEggCatalog getEggCatalog,
  required EggService eggService,
}) {
  final router = Router();

  router.get('/config', (Request _) async {
    final catalog = await getEggCatalog();
    return jsonResponse(catalog.toJson());
  });

  router.get('/active', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final progress = await eggService.getActiveEgg(user.uid);
    return jsonResponse(progress.toJson());
  });

  router.get('/progress', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final progress = await eggService.getProgress(user.uid);
    return jsonResponse(progress.toJson());
  });

  router.post('/<eggId>/tap', (Request request, String eggId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    var taps = 1;
    final body = await request.readAsString();
    if (body.trim().isNotEmpty) {
      try {
        final map = jsonDecode(body) as Map<String, Object?>;
        if (map['taps'] is num) {
          taps = (map['taps'] as num).toInt();
        }
      } catch (_) {}
    }

    final updated = await eggService.tap(user.uid, eggId, taps: taps);
    return jsonResponse(updated.toJson());
  });

  router.post('/<eggId>/complete', (Request request, String eggId) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final updated = await eggService.complete(user.uid, eggId);
    return jsonResponse(updated.toJson());
  });

  return router.call;
}
