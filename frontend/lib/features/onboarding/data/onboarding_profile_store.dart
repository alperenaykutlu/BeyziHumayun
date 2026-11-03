import 'package:shared_preferences/shared_preferences.dart';

typedef OnboardingProfile = ({
  int age,
  String? gender,
  List<String> interests,
  String? playGamesPlayerId,
  String? playGamesDisplayName,
  DateTime? localStartedAt,
});

/// Local onboarding choices; no Firebase service is touched here.
final class OnboardingProfileStore {
  static const _age = 'onboarding.profile.age';
  static const _gender = 'onboarding.profile.gender';
  static const _interests = 'onboarding.profile.interests';
  static const _playGamesPlayerId = 'onboarding.profile.playGamesPlayerId';
  static const _playGamesDisplayName =
      'onboarding.profile.playGamesDisplayName';
  static const _localStartedAt = 'onboarding.profile.localStartedAt';

  Future<OnboardingProfile> read() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      age: (prefs.getInt(_age) ?? 18).clamp(7, 100),
      gender: prefs.getString(_gender),
      interests: prefs.getStringList(_interests) ?? <String>[],
      playGamesPlayerId: prefs.getString(_playGamesPlayerId),
      playGamesDisplayName: prefs.getString(_playGamesDisplayName),
      localStartedAt: switch (prefs.getInt(_localStartedAt)) {
        final milliseconds? =>
          DateTime.fromMillisecondsSinceEpoch(milliseconds),
        null => null,
      },
    );
  }

  Future<void> saveAge(int age) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setInt(_age, age.clamp(7, 100))) {
      throw StateError('Age preference could not be saved.');
    }
    // A new age range requires a new interest selection.
    if (!await prefs.remove(_interests)) {
      throw StateError('Interests could not be reset.');
    }
  }

  Future<void> saveInterests(Iterable<String> interests) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setStringList(_interests, interests.toList())) {
      throw StateError('Interests could not be saved.');
    }
  }

  Future<void> saveGender(String gender) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_gender, gender)) {
      throw StateError('Gender preference could not be saved.');
    }
  }

  Future<void> savePlayGamesProfile(
      {required String id, required String name}) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_playGamesPlayerId, id) ||
        !await prefs.setString(_playGamesDisplayName, name)) {
      throw StateError('Play Games profile could not be saved.');
    }
  }
}
