import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/toys/application/toy_service.dart';

Handler createToyRoutes(ToyService toyService) {
  final router = Router();

  router.get('/shelves', (Request _) async {
    final shelves = await toyService.getShelves();
    return jsonResponse({'shelves': shelves.map((s) => s.toJson()).toList()});
  });

  router.get('/areas', (Request request) async {
    final shelfId = request.url.queryParameters['shelfId'];
    final areas = await toyService.getAreas(shelfId: shelfId);
    return jsonResponse({'areas': areas.map((a) => a.toJson()).toList()});
  });

  router.get('/progress', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final progress = await toyService.getProgress(user.uid);
    return jsonResponse(progress.toJson());
  });

  router.get('/', (Request request) async {
    final shelfId = request.url.queryParameters['shelfId'];
    final areaId = request.url.queryParameters['areaId'];
    final limit = int.tryParse(request.url.queryParameters['limit'] ?? '50') ?? 50;
    final offset = int.tryParse(request.url.queryParameters['offset'] ?? '0') ?? 0;

    final toys = await toyService.getToys(
      shelfId: shelfId,
      areaId: areaId,
      limit: limit,
      offset: offset,
    );
    return jsonResponse({'toys': toys.map((t) => t.toJson()).toList()});
  });

  router.get('/<toyId>', (Request _, String toyId) async {
    final toy = await toyService.getToyById(toyId);
    if (toy == null) throw const NotFoundException('Oyuncak bulunamadı.');
    return jsonResponse(toy.toJson());
  });

  return router.call;
}
