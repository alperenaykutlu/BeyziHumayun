sealed class AppException implements Exception {
  const AppException(this.code, this.message, this.statusCode);

  final String code;
  final String message;
  final int statusCode;

  @override
  String toString() => '$code: $message';
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException()
      : super('unauthenticated', 'Kimlik doğrulaması gerekli.', 401);
}

final class ForbiddenException extends AppException {
  const ForbiddenException()
      : super('permission-denied', 'Bu işlem için yetkiniz yok.', 403);
}

final class NotFoundException extends AppException {
  const NotFoundException()
      : super('not-found', 'İstenen kaynak bulunamadı.', 404);
}

final class ConflictException extends AppException {
  const ConflictException(String code, String message)
      : super(code, message, 409);
}

final class ValidationException extends AppException {
  const ValidationException(String message)
      : super('invalid-argument', message, 400);
}

final class RateLimitException extends AppException {
  const RateLimitException()
      : super('resource-exhausted', 'Çok fazla istek gönderildi.', 429);
}

final class DependencyUnavailableException extends AppException {
  const DependencyUnavailableException()
      : super(
            'unavailable', 'Bağımlı servis geçici olarak kullanılamıyor.', 503);
}
