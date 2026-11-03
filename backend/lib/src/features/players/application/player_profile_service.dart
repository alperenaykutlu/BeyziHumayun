import '../../../core/errors/app_exception.dart';
import '../domain/player_profile.dart';
import '../domain/repositories/player_profile_repository.dart';

final class PlayerProfileService {
  const PlayerProfileService(this._repository);

  final PlayerProfileRepository _repository;

  Future<PlayerProfile> getMyProfile(String uid) async {
    final profile = await _repository.findByUid(uid);
    if (profile == null) throw const NotFoundException();
    return profile;
  }

  Future<PlayerProfile> register({
    required String uid,
    required Object? displayName,
    required Object? ageGroup,
    Object? toyPreferences = const <String>[],
    Object? avatarId,
  }) {
    final name = _requiredText(displayName, 'displayName', maximumLength: 40);
    final group = _parseAgeGroup(ageGroup);
    final preferences = _parsePreferences(toyPreferences);
    final avatar = avatarId == null
        ? null
        : _requiredText(avatarId, 'avatarId', maximumLength: 64);
    final now = DateTime.now().toUtc();

    return _repository.createIfMissing(
      PlayerProfile(
        uid: uid,
        displayName: name,
        ageGroup: group,
        toyPreferences: preferences,
        avatarId: avatar,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<PlayerProfile> updateMyProfile(
    String uid,
    Map<String, Object?> input,
  ) async {
    const allowedFields = {
      'displayName',
      'ageGroup',
      'toyPreferences',
      'avatarId',
    };
    if (input.isEmpty || input.keys.any((key) => !allowedFields.contains(key))) {
      throw const ValidationException(
        'Güncellenecek alanlar geçersiz veya boş.',
      );
    }

    final changes = <String, Object?>{};
    if (input.containsKey('displayName')) {
      changes['displayName'] =
          _requiredText(input['displayName'], 'displayName', maximumLength: 40);
    }
    if (input.containsKey('ageGroup')) {
      changes['ageGroup'] = _parseAgeGroup(input['ageGroup']).value;
    }
    if (input.containsKey('toyPreferences')) {
      changes['toyPreferences'] = _parsePreferences(input['toyPreferences']);
    }
    if (input.containsKey('avatarId')) {
      final value = input['avatarId'];
      changes['avatarId'] = value == null
          ? null
          : _requiredText(value, 'avatarId', maximumLength: 64);
    }
    return _repository.update(uid, changes);
  }

  static String _requiredText(
    Object? value,
    String field, {
    required int maximumLength,
  }) {
    if (value is! String) {
      throw ValidationException('$field metin olmalıdır.');
    }
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.length > maximumLength) {
      throw ValidationException(
        '$field 1 ile $maximumLength karakter arasında olmalıdır.',
      );
    }
    return normalized;
  }

  static List<String> _parsePreferences(Object? value) {
    if (value is! List || value.length > 20) {
      throw const ValidationException(
        'toyPreferences en fazla 20 metin değerinden oluşmalıdır.',
      );
    }
    final preferences = <String>{};
    for (final preference in value) {
      preferences.add(_requiredText(
        preference,
        'toyPreferences öğesi',
        maximumLength: 64,
      ));
    }
    return preferences.toList(growable: false);
  }

  static PlayerAgeGroup _parseAgeGroup(Object? value) {
    try {
      return PlayerAgeGroup.parse(value);
    } on FormatException {
      throw const ValidationException(
        'ageGroup 0-7, 7-12, 12-16 veya 16+ olmalıdır.',
      );
    }
  }
}
