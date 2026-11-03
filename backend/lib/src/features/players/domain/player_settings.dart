final class PlayerSettings {
  const PlayerSettings({
    required this.locale,
    required this.notificationsEnabled,
    required this.gameSoundsEnabled,
    required this.musicEnabled,
    required this.updatedAt,
  });

  static const defaults = PlayerSettings(
    locale: 'tr',
    notificationsEnabled: true,
    gameSoundsEnabled: true,
    musicEnabled: true,
    updatedAt: null,
  );

  final String locale;
  final bool notificationsEnabled;
  final bool gameSoundsEnabled;
  final bool musicEnabled;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
        'locale': locale,
        'notificationsEnabled': notificationsEnabled,
        'gameSoundsEnabled': gameSoundsEnabled,
        'musicEnabled': musicEnabled,
        if (updatedAt != null) 'updatedAt': updatedAt!.toUtc().toIso8601String(),
      };
}
