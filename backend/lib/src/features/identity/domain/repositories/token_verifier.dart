import '../../../../core/security/authenticated_user.dart';

abstract interface class TokenVerifier {
  Future<AuthenticatedUser> verify({
    required String idToken,
    String? appCheckToken,
  });
}
