import 'package:google_cloud_firestore/google_cloud_firestore.dart';

import '../domain/player_settings.dart';
import '../domain/repositories/player_settings_repository.dart';

final class FirestorePlayerSettingsRepository
    implements PlayerSettingsRepository {
  const FirestorePlayerSettingsRepository(this._firestore);

  final Firestore _firestore;

  DocumentReference<Map<String, Object?>> _reference(String uid) => _firestore
      .collection('users')
      .doc(uid)
      .collection('settings')
      .doc('profile');

  @override
  Future<PlayerSettings> findByUid(String uid) async {
    final snapshot = await _reference(uid).get();
    final data = snapshot.data();
    if (data == null) return PlayerSettings.defaults;
    return PlayerSettings(
      locale: data['locale'] as String? ?? PlayerSettings.defaults.locale,
      notificationsEnabled: data['notificationsEnabled'] as bool? ?? true,
      gameSoundsEnabled: data['gameSoundsEnabled'] as bool? ?? true,
      musicEnabled: data['musicEnabled'] as bool? ?? true,
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  @override
  Future<PlayerSettings> update(
    String uid,
    Map<String, Object?> changes,
  ) async {
    await _reference(uid).set(
      {
        ...changes,
        'updatedAt': FieldValue.serverTimestamp,
      },
      options: SetOptions.merge(),
    );
    return findByUid(uid);
  }

  DateTime? _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    return null;
  }
}
