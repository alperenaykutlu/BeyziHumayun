import '../domain/repositories/privacy_acknowledgement_repository.dart';

final class PrivacyService {
  const PrivacyService(this._repository);

  final PrivacyAcknowledgementRepository _repository;

  Map<String, Object?> getNotices() {
    return {
      'notices': [
        {
          'id': 'kvkk_clarification',
          'title': 'KVKK Aydınlatma Metni',
          'version': '1.0',
          'summary': 'Kişisel Verilerin Korunması Kanunu uyarınca bilgilendirme metnidir.',
          'url': 'https://pinyata.app/privacy/kvkk',
        },
        {
          'id': 'explicit_consent',
          'title': 'Açık Rıza Metni',
          'version': '1.0',
          'summary': 'Kişiselleştirilmiş oyun deneyimi ve güvenlik için veri işleme onayı.',
          'url': 'https://pinyata.app/privacy/consent',
        },
        {
          'id': 'child_safety',
          'title': 'Çocuk Kullanıcı & Ebeveyn Bilgilendirmesi',
          'version': '1.0',
          'summary': 'Çocukların güvenliği için alınan teknik ve idari tedbirler.',
          'url': 'https://pinyata.app/privacy/child-safety',
        },
      ],
    };
  }

  Future<void> recordAcknowledgement({
    required String uid,
    required String eventId,
    required String noticeId,
    required String noticeVersion,
    required bool acknowledged,
  }) {
    return _repository.record(
      uid: uid,
      eventId: eventId,
      noticeId: noticeId,
      noticeVersion: noticeVersion,
      acknowledged: acknowledged,
    );
  }

  Future<void> recordConsent({
    required String uid,
    required String consentType,
    required bool granted,
  }) {
    return _repository.recordConsent(
      uid: uid,
      consentType: consentType,
      granted: granted,
    );
  }

  Future<String> submitRequest({
    required String uid,
    required String requestType,
    required String details,
  }) {
    return _repository.submitPrivacyRequest(
      uid: uid,
      requestType: requestType,
      details: details,
    );
  }

  Future<void> requestDataDeletion({
    required String uid,
    required String reason,
  }) {
    return _repository.requestDataDeletion(
      uid: uid,
      reason: reason,
    );
  }
}
