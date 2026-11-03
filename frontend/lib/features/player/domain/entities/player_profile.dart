enum AgeGroup { under7, age7to12, age12to16, age16Plus }

final class PlayerProfile {
  const PlayerProfile({
    required this.id,
    required this.ageGroup,
    required this.createdAt,
    required this.consentStatus,
  });

  final String id;
  final AgeGroup ageGroup;
  final DateTime createdAt;
  final ParentalConsentStatus consentStatus;

  bool get requiresParentalConsent =>
      ageGroup == AgeGroup.under7 || ageGroup == AgeGroup.age7to12;
}

enum ParentalConsentStatus { notRequired, pending, granted, denied }
