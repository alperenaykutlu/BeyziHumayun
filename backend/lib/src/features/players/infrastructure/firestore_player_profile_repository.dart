import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/player_profile.dart';
import '../domain/repositories/player_profile_repository.dart';

final class FirestorePlayerProfileRepository
    implements PlayerProfileRepository {
  const FirestorePlayerProfileRepository(this._firestore);

  final Firestore _firestore;

  CollectionReference<Map<String, Object?>> get _users =>
      _firestore.collection('users');

  DocumentReference<Map<String, Object?>> _settingsReference(String uid) =>
      _users.doc(uid).collection('settings').doc('profile');

  @override
  Future<PlayerProfile?> findByUid(String uid) async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    return data == null ? null : _fromData(uid, data);
  }

  @override
  Future<PlayerProfile> createIfMissing(PlayerProfile profile) async {
    final reference = _users.doc(profile.uid);
    final settingsReference = _settingsReference(profile.uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final settingsSnapshot = await transaction.get(settingsReference);
      if (!snapshot.exists) {
        transaction.set(reference, {
          'uid': profile.uid,
          'displayName': profile.displayName,
          'ageGroup': profile.ageGroup.value,
          'toyPreferences': profile.toyPreferences,
          if (profile.avatarId != null) 'avatarId': profile.avatarId,
          'createdAt': FieldValue.serverTimestamp,
          'updatedAt': FieldValue.serverTimestamp,
          'profileVersion': 1,
        });
      }
      if (!settingsSnapshot.exists) {
        transaction.set(settingsReference, {
          'locale': 'tr',
          'notificationsEnabled': true,
          'gameSoundsEnabled': true,
          'musicEnabled': true,
          'updatedAt': FieldValue.serverTimestamp,
        });
      }
    });

    final createdOrExisting = await findByUid(profile.uid);
    if (createdOrExisting == null) {
      throw StateError('Player profile missing after registration transaction.');
    }
    return createdOrExisting;
  }

  @override
  Future<PlayerProfile> update(String uid, Map<String, Object?> changes) async {
    final reference = _users.doc(uid);
    final snapshot = await reference.get();
    if (!snapshot.exists) throw const NotFoundException();

    final firestoreChanges = <String, Object?>{
      ...changes,
      'updatedAt': FieldValue.serverTimestamp,
    };
    if (firestoreChanges['avatarId'] == null && changes.containsKey('avatarId')) {
      firestoreChanges['avatarId'] = FieldValue.delete;
    }
    await reference.update(firestoreChanges);

    final updated = await findByUid(uid);
    if (updated == null) throw const NotFoundException();
    return updated;
  }

  PlayerProfile _fromData(String uid, Map<String, Object?> data) {
    return PlayerProfile(
      uid: uid,
      displayName: data['displayName'] as String,
      ageGroup: PlayerAgeGroup.parse(data['ageGroup']),
      toyPreferences: (data['toyPreferences'] as List<Object?>? ?? const [])
          .cast<String>(),
      avatarId: data['avatarId'] as String?,
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    throw const FormatException('Firestore profile timestamp is invalid.');
  }
}
