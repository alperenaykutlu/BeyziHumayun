import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/http/json_response.dart';
import '../../core/security/authenticated_user.dart';
import '../../features/privacy/application/privacy_service.dart';

Handler createPrivacyRoutes(PrivacyService privacyService) {
  final router = Router();

  router.get('/notices', (Request _) {
    return jsonResponse(privacyService.getNotices());
  });

  router.post('/acknowledgements', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await _readJsonObject(request);
    await privacyService.recordAcknowledgement(
      uid: user.uid,
      eventId: body['eventId'] as String? ?? '',
      noticeId: body['noticeId'] as String? ?? '',
      noticeVersion: body['noticeVersion'] as String? ?? '',
      acknowledged: body['acknowledged'] == true,
    );
    return jsonResponse({
      'eventId': body['eventId'],
      'recorded': true,
    });
  });

  router.post('/consents', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await _readJsonObject(request);
    final consentType = body['consentType'] as String?;
    final granted = body['granted'] == true;

    if (consentType == null || consentType.isEmpty) {
      throw const ValidationException('consentType zorunludur.');
    }

    await privacyService.recordConsent(
      uid: user.uid,
      consentType: consentType,
      granted: granted,
    );
    return jsonResponse({'status': 'ok', 'consentType': consentType, 'granted': granted});
  });

  router.post('/requests', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await _readJsonObject(request);
    final requestType = body['requestType'] as String?;
    final details = (body['details'] as String?) ?? '';

    if (requestType == null || requestType.isEmpty) {
      throw const ValidationException('requestType zorunludur.');
    }

    final requestId = await privacyService.submitRequest(
      uid: user.uid,
      requestType: requestType,
      details: details,
    );
    return jsonResponse({'requestId': requestId, 'status': 'received'}, statusCode: 201);
  });

  router.post('/data-deletion', (Request request) async {
    final user = request.context[authenticatedUserContextKey] as AuthenticatedUser;
    final body = await _readJsonObject(request);
    final reason = (body['reason'] as String?) ?? 'Kullanıcı talebi';

    await privacyService.requestDataDeletion(uid: user.uid, reason: reason);
    return jsonResponse({'status': 'pending_deletion'});
  });

  return router.call;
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
