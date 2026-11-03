import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/sync/application/sync_service.dart';
import '../../features/sync/domain/sync_event.dart';

Handler createSyncRoutes(SyncService syncService) {
  final router = Router();

  router.post('/events', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await request.readAsString();
    if (body.isEmpty) throw const ValidationException('Request body zorunludur.');
    final json = jsonDecode(body) as Map<String, Object?>;

    final rawEvents = (json['events'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    final events = rawEvents.map((e) => ClientSyncEvent.fromJson(e)).toList();

    final result = await syncService.processEvents(
      userId: user.uid,
      events: events,
    );
    return jsonResponse(result.toJson());
  });

  return router.call;
}
