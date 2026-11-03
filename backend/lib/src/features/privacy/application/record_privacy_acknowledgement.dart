import '../../../core/errors/app_exception.dart';
import '../domain/repositories/privacy_acknowledgement_repository.dart';

final class RecordPrivacyAcknowledgement {
  const RecordPrivacyAcknowledgement(this._repository);

  final PrivacyAcknowledgementRepository _repository;

  Future<void> call({
    required String uid,
    required Object? eventId,
    required Object? noticeId,
    required Object? noticeVersion,
    required Object? acknowledged,
  }) async {
    final id = _requiredText(eventId, 'eventId', maximumLength: 64);
    if (!RegExp(r'^[a-zA-Z0-9_-]{16,64}$').hasMatch(id)) {
      throw const ValidationException('eventId biçimi geçersiz.');
    }
    await _repository.record(
      uid: uid,
      eventId: id,
      noticeId: _requiredText(noticeId, 'noticeId', maximumLength: 80),
      noticeVersion:
          _requiredText(noticeVersion, 'noticeVersion', maximumLength: 40),
      acknowledged: _requiredBoolean(acknowledged, 'acknowledged'),
    );
  }

  String _requiredText(
    Object? value,
    String field, {
    required int maximumLength,
  }) {
    if (value is! String) {
      throw ValidationException('$field metin olmalıdır.');
    }
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.length > maximumLength) {
      throw ValidationException('$field uzunluğu geçersiz.');
    }
    return normalized;
  }

  bool _requiredBoolean(Object? value, String field) {
    if (value is! bool) throw ValidationException('$field boolean olmalıdır.');
    return value;
  }
}
