import 'package:firebase_admin_sdk/app_check.dart';
import 'package:firebase_admin_sdk/auth.dart';
import 'package:firebase_admin_sdk/firebase_admin_sdk.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/security/authenticated_user.dart';
import '../domain/repositories/token_verifier.dart';

final class FirebaseTokenVerifier implements TokenVerifier {
  const FirebaseTokenVerifier({
    required Auth auth,
    required AppCheck appCheck,
    required bool requireAppCheck,
  })  : _auth = auth,
        _appCheck = appCheck,
        _requireAppCheck = requireAppCheck;

  final Auth _auth;
  final AppCheck _appCheck;
  final bool _requireAppCheck;

  @override
  Future<AuthenticatedUser> verify({
    required String idToken,
    String? appCheckToken,
  }) async {
    try {
      if (_requireAppCheck) {
        if (appCheckToken == null || appCheckToken.isEmpty) {
          throw const UnauthorizedException();
        }
        await _appCheck.verifyToken(appCheckToken);
      }

      final decoded = await _auth.verifyIdToken(idToken, checkRevoked: true);
      return AuthenticatedUser(
        uid: decoded.uid,
        claims: Map<String, Object?>.from(decoded.claims),
      );
    } on UnauthorizedException {
      rethrow;
    } catch (_) {
      // Do not expose token verification details to callers.
      throw const UnauthorizedException();
    }
  }
}
