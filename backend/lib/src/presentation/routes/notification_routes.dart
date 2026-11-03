import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/notifications/application/notification_service.dart';

Handler createNotificationRoutes(NotificationService notificationService) {
  final router = Router();

  router.get('/', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final limit = int.tryParse(request.url.queryParameters['limit'] ?? '50') ?? 50;
    final list = await notificationService.getMyNotifications(user.uid, limit: limit);
    return jsonResponse({'notifications': list.map((n) => n.toJson()).toList()});
  });

  router.patch('/<id>/read', (Request request, String id) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    await notificationService.markAsRead(user.uid, id);
    return jsonResponse({'status': 'ok'});
  });

  return router.call;
}
