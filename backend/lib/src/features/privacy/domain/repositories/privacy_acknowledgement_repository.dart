abstract interface class PrivacyAcknowledgementRepository {
  Future<void> record({
    required String uid,
    required String eventId,
    required String noticeId,
    required String noticeVersion,
    required bool acknowledged,
  });

  Future<void> recordConsent({
    required String uid,
    required String consentType,
    required bool granted,
  });

  Future<String> submitPrivacyRequest({
    required String uid,
    required String requestType,
    required String details,
  });

  Future<void> requestDataDeletion({
    required String uid,
    required String reason,
  });
}
