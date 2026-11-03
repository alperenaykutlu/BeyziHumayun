sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ValidationException extends AppException {
  const ValidationException(super.message);
}

final class InsufficientDiamondsException extends AppException {
  const InsufficientDiamondsException()
      : super('Yetersiz elmas bakiyesi.');
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException() : super('Bu işlem için oturum açılmalıdır.');
}
