import 'package:google_cloud_firestore/google_cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../domain/notification.dart';
import '../domain/repositories/notification_repository.dart';

final class FirestoreNotificationRepository implements NotificationRepository {
  const FirestoreNotificationRepository(this._firestore);

  final Firestore _firestore;

  CollectionReference<Map<String, Object?>> _notifsCol(String userId) =>
      _firestore.collection('users').doc(userId).collection('notifications');

  @override
  Future<List<AppNotification>> getNotifications(String userId, {int limit = 50}) async {
    final snapshot = await _notifsCol(userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => _parse(doc.id, doc.data())).toList();
  }

  @override
  Future<void> markAsRead(String userId, String notificationId) async {
    await _notifsCol(userId).doc(notificationId).update({
      'read': true,
      'readAt': FieldValue.serverTimestamp,
    });
  }

  @override
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, Object?> metadata = const {},
  }) async {
    final notifId = const Uuid().v4();
    await _notifsCol(userId).doc(notifId).set({
      'id': notifId,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'read': false,
      'metadata': metadata,
      'createdAt': FieldValue.serverTimestamp,
    });
  }

  AppNotification _parse(String id, Map<String, Object?> data) {
    return AppNotification(
      id: id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      body: data['body'] as String,
      type: data['type'] as String,
      read: data['read'] == true,
      createdAt: _toDateTime(data['createdAt']),
      metadata: (data['metadata'] as Map<String, Object?>? ?? const {}),
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
