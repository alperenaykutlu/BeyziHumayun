import '../player_settings.dart';

abstract interface class PlayerSettingsRepository {
  Future<PlayerSettings> findByUid(String uid);

  Future<PlayerSettings> update(String uid, Map<String, Object?> changes);
}
