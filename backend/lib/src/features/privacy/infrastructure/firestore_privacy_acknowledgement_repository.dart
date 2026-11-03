import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/repositories/privacy_acknowledgement_repository.dart';

final class FirestorePrivacyAcknowledgementRepository
    implements PrivacyAcknowledgementRepository {
  const FirestorePrivacyAcknowledgementRepository(this._firestore);

  final Firestore _firestore;

  @override
  Future<void> record({
    required String uid,
    required String eventId,
    required String noticeId,
    required String noticeVersion,
    required bool acknowledged,
  }) async {
    final reference = _firestore
        .collection('users')
        .doc(uid)
        .collection('privacyAcknowledgements')
        .doc(eventId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) {
        final existing = snapshot.data();
        if (existing?['noticeId'] == noticeId &&
            existing?['noticeVersion'] == noticeVersion &&
            existing?['acknowledged'] == acknowledged) {
          return;
        }
        throw const ConflictException(
          'eventId daha önce farklı bir kayıt için kullanılmış.',
        );
      }

      transaction.create(reference, {
        'eventId': eventId,
        'noticeId': noticeId,
        'noticeVersion': noticeVersion,
        'acknowledged': acknowledged,
        'recordedAt': FieldValue.serverTimestamp,
      });
    });
  }

  @override
  Future<void> recordConsent({
    required String uid,
    required String consentType,
    required bool granted,
  }) async {
    final consentDoc = _firestore
        .collection('users')
        .doc(uid)
        .collection('consents')
        .doc(consentType);

    await consentDoc.set({
      'consentType': consentType,
      'granted': granted,
      'updatedAt': FieldValue.serverTimestamp,
    });
  }

  @override
  Future<String> submitPrivacyRequest({
    required String uid,
    required String requestType,
    required String details,
  }) async {
    final requestId = const Uuid().v4();
    final requestDoc = _firestore
        .collection('users')
        .doc(uid)
        .collection('privacyRequests')
        .doc(requestId);

    await requestDoc.set({
      'requestId': requestId,
      'uid': uid,
      'requestType': requestType, // 'access', 'rectification', 'restriction'
      'details': details,
      'status': 'pending_review',
      'createdAt': FieldValue.serverTimestamp,
    });

    return requestId;
  }

  @override
  Future<void> requestDataDeletion({
    required String uid,
    required String reason,
  }) async {
    final userDoc = _firestore.collection('users').doc(uid);
    final outboxDoc = _firestore.collection('outbox').doc(const Uuid().v4());

    await _firestore.runTransaction((transaction) async {
      transaction.update(userDoc, {
        'status': 'pending_deletion',
        'deletionRequestedAt': FieldValue.serverTimestamp,
        'deletionReason': reason,
      });

      transaction.set(outboxDoc, {
        'aggregateId': uid,
        'eventType': 'AccountDeletionRequested',
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp,
      });
    });
  }
}
