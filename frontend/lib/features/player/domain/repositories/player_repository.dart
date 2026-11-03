import '../entities/player_profile.dart';

abstract interface class PlayerRepository {
  Future<PlayerProfile?> getCurrentProfile();
  Future<PlayerProfile> createProfile({
    required AgeGroup ageGroup,
    required ParentalConsentStatus consentStatus,
  });
}
