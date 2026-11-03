import '../../../core/errors/app_exception.dart';
import '../domain/player_settings.dart';
import '../domain/repositories/player_profile_repository.dart';
import '../domain/repositories/player_settings_repository.dart';

final class PlayerSettingsService {
  const PlayerSettingsService({
    required PlayerProfileRepository profiles,
    required PlayerSettingsRepository settings,
  })  : _profiles = profiles,
        _settings = settings;

  final PlayerProfileRepository _profiles;
  final PlayerSettingsRepository _settings;

  Future<PlayerSettings> getMySettings(String uid) async {
    if (await _profiles.findByUid(uid) == null) {
      throw const NotFoundException();
    }
    return _settings.findByUid(uid);
  }

  Future<PlayerSettings> updateMySettings(
    String uid,
    Map<String, Object?> input,
  ) async {
    if (await _profiles.findByUid(uid) == null) {
      throw const NotFoundException();
    }

    const allowedFields = {
      'locale',
      'notificationsEnabled',
      'gameSoundsEnabled',
      'musicEnabled',
    };
    if (input.isEmpty || input.keys.any((key) => !allowedFields.contains(key))) {
      throw const ValidationException('Ayar alanları geçersiz veya boş.');
    }

    final changes = <String, Object?>{};
    if (input.containsKey('locale')) {
      final locale = input['locale'];
      const supportedLocales = {'tr', 'en'};
      if (locale is! String || !supportedLocales.contains(locale)) {
        throw const ValidationException('locale tr veya en olmalıdır.');
      }
      changes['locale'] = locale;
    }
    for (final key in const {
      'notificationsEnabled',
      'gameSoundsEnabled',
      'musicEnabled',
    }) {
      if (input.containsKey(key)) {
        final value = input[key];
        if (value is! bool) {
          throw ValidationException('$key boolean olmalıdır.');
        }
        changes[key] = value;
      }
    }
    return _settings.update(uid, changes);
  }
}
