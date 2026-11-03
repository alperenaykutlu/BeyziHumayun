import '../player_profile.dart';

abstract interface class PlayerProfileRepository {
  Future<PlayerProfile?> findByUid(String uid);

  /// Creates the profile only if it does not already exist.
  Future<PlayerProfile> createIfMissing(PlayerProfile profile);

  Future<PlayerProfile> update(String uid, Map<String, Object?> changes);
}
