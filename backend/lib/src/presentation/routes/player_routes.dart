import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/players/application/player_dashboard_service.dart';
import '../../features/players/application/player_profile_service.dart';
import '../../features/players/application/player_settings_service.dart';

Handler createPlayerRoutes(
  PlayerProfileService service,
  PlayerSettingsService settingsService,
  PlayerDashboardService dashboardService,
) {
  final router = Router();

  router.get('/dashboard', (Request request) async {
    final user = _authenticatedUser(request);
    final dashboard = await dashboardService.getDashboard(user.uid);
    return jsonResponse(dashboard.toJson());
  });

  router.post('/register', (Request request) async {
    final user = _authenticatedUser(request);
    final body = await _readJsonObject(request);
    const allowedFields = {
      'displayName',
      'ageGroup',
      'toyPreferences',
      'avatarId',
    };
    if (body.keys.any((key) => !allowedFields.contains(key))) {
      throw const ValidationException('Profil alanları geçersiz.');
    }
    final profile = await service.register(
      uid: user.uid,
      displayName: body['displayName'],
      ageGroup: body['ageGroup'],
      toyPreferences: body['toyPreferences'] ?? const <String>[],
      avatarId: body['avatarId'],
    );
    return jsonResponse(profile.toJson());
  });

  router.get('/me', (Request request) async {
    final user = _authenticatedUser(request);
    final profile = await service.getMyProfile(user.uid);
    return jsonResponse(profile.toJson());
  });

  router.patch('/me', (Request request) async {
    final user = _authenticatedUser(request);
    final body = await _readJsonObject(request);
    final profile = await service.updateMyProfile(user.uid, body);
    return jsonResponse(profile.toJson());
  });

  router.get('/me/settings', (Request request) async {
    final user = _authenticatedUser(request);
    final settings = await settingsService.getMySettings(user.uid);
    return jsonResponse(settings.toJson());
  });

  router.patch('/me/settings', (Request request) async {
    final user = _authenticatedUser(request);
    final body = await _readJsonObject(request);
    final settings = await settingsService.updateMySettings(user.uid, body);
    return jsonResponse(settings.toJson());
  });

  return router.call;
}

AuthenticatedUser _authenticatedUser(Request request) {
  final user = request.context[authenticatedUserContextKey];
  if (user is! AuthenticatedUser) throw const UnauthorizedException();
  return user;
}

Future<Map<String, Object?>> _readJsonObject(Request request) async {
  final contentLength = int.tryParse(request.headers['content-length'] ?? '');
  if (contentLength != null && contentLength > 8192) {
    throw const ValidationException('İstek gövdesi çok büyük.');
  }
  final body = await request.readAsString();
  if (body.length > 8192) {
    throw const ValidationException('İstek gövdesi çok büyük.');
  }
  try {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) {
      throw const ValidationException('JSON nesnesi bekleniyor.');
    }
    return decoded;
  } on FormatException {
    throw const ValidationException('JSON biçimi geçersiz.');
  }
}
