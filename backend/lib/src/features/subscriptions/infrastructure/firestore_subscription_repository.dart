import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/repositories/subscription_repository.dart';
import '../domain/subscription.dart';

final class FirestoreSubscriptionRepository implements SubscriptionRepository {
  const FirestoreSubscriptionRepository(this._firestore);

  final Firestore _firestore;

  DocumentReference<Map<String, Object?>> _subDoc(String userId) =>
      _firestore.collection('users').doc(userId).collection('subscriptions').doc('current');

  DocumentReference<Map<String, Object?>> _userDoc(String userId) =>
      _firestore.collection('users').doc(userId);

  @override
  Future<UserSubscription?> getSubscription(String userId) async {
    final doc = await _subDoc(userId).get();
    final data = doc.data();
    if (data == null) return null;
    return _parse(userId, data);
  }

  @override
  Future<UserSubscription> activateOrRenew({
    required String userId,
    required SubscriptionTier tier,
    required String provider,
    required String purchaseToken,
    Duration? duration,
  }) async {
    final subDoc = _subDoc(userId);
    final userDoc = _userDoc(userId);

    return await _firestore.runTransaction<UserSubscription>((transaction) async {
      final snap = await transaction.get(subDoc);
      final now = DateTime.now().toUtc();
      final period = duration ?? Duration(days: tier.days);

      DateTime expiresAt = now.add(period);
      if (snap.exists && snap.data() != null) {
        final existing = _parse(userId, snap.data()!);
        if (existing.expiresAt.isAfter(now)) {
          // Mevcut sürenin üzerine ekle
          expiresAt = existing.expiresAt.add(period);
        }
      }

      final subscription = UserSubscription(
        userId: userId,
        tier: tier,
        status: SubscriptionStatus.active,
        startsAt: now,
        expiresAt: expiresAt,
        autoRenewing: true,
        provider: provider,
        originalPurchaseToken: purchaseToken,
      );

      transaction.set(subDoc, {
        'userId': userId,
        'tier': tier.value,
        'status': SubscriptionStatus.active.value,
        'startsAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(expiresAt),
        'autoRenewing': true,
        'provider': provider,
        'originalPurchaseToken': purchaseToken,
        'updatedAt': FieldValue.serverTimestamp,
      });

      // Profil üzerinde denormalize premium bayrağı
      transaction.update(userDoc, {
        'isPremium': true,
        'premiumExpiresAt': Timestamp.fromDate(expiresAt),
        'updatedAt': FieldValue.serverTimestamp,
      });

      return subscription;
    });
  }

  @override
  Future<UserSubscription> cancel(String userId) async {
    final subDoc = _subDoc(userId);
    final snap = await subDoc.get();
    if (!snap.exists || snap.data() == null) {
      throw const NotFoundException('Aktif abonelik bulunamadı.');
    }

    final data = snap.data()!;
    final now = DateTime.now().toUtc();
    final expiresAt = _toDateTime(data['expiresAt']);

    final newStatus = expiresAt.isAfter(now)
        ? SubscriptionStatus.cancelled
        : SubscriptionStatus.expired;

    await subDoc.update({
      'status': newStatus.value,
      'autoRenewing': false,
      'updatedAt': FieldValue.serverTimestamp,
    });

    return UserSubscription(
      userId: userId,
      tier: SubscriptionTier.parse(data['tier']),
      status: newStatus,
      startsAt: _toDateTime(data['startsAt']),
      expiresAt: expiresAt,
      autoRenewing: false,
      provider: (data['provider'] as String?) ?? 'google_play',
    );
  }

  UserSubscription _parse(String userId, Map<String, Object?> data) {
    return UserSubscription(
      userId: userId,
      tier: SubscriptionTier.parse(data['tier']),
      status: SubscriptionStatus.parse(data['status']),
      startsAt: _toDateTime(data['startsAt']),
      expiresAt: _toDateTime(data['expiresAt']),
      autoRenewing: data['autoRenewing'] == true,
      provider: (data['provider'] as String?) ?? 'google_play',
      originalPurchaseToken: data['originalPurchaseToken'] as String?,
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return DateTime.now().toUtc();
  }
}
