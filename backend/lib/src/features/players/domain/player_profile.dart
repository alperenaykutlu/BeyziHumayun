enum PlayerAgeGroup {
  age0To7('0-7'),
  age7To12('7-12'),
  age12To16('12-16'),
  age16Plus('16+');

  const PlayerAgeGroup(this.value);

  final String value;

  static PlayerAgeGroup parse(Object? value) {
    for (final group in values) {
      if (group.value == value) return group;
    }
    throw FormatException('ageGroup değerlerinden biri olmalıdır: '
        '${values.map((group) => group.value).join(', ')}.');
  }
}

final class PlayerProfile {
  const PlayerProfile({
    required this.uid,
    required this.displayName,
    required this.ageGroup,
    required this.toyPreferences,
    required this.createdAt,
    required this.updatedAt,
    this.avatarId,
  });

  final String uid;
  final String displayName;
  final PlayerAgeGroup ageGroup;
  final List<String> toyPreferences;
  final String? avatarId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'ageGroup': ageGroup.value,
        'toyPreferences': toyPreferences,
        if (avatarId != null) 'avatarId': avatarId,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };
}
