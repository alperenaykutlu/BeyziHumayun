import 'package:shared_preferences/shared_preferences.dart';
import '../domain/onboarding_repository.dart';

final class OnboardingLocalRepository implements OnboardingRepository {
  static const completedKey = 'onboarding.completed';
  static const sceneKey = 'onboarding.scene';
  static const profileVersionKey = 'onboarding.profile.version';
  static const localStartedAtKey = 'onboarding.profile.localStartedAt';
  @override
  Future<({bool completed, int scene})> read() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(completedKey) ?? false;
    final needsNewProfile =
        completed && (prefs.getInt(profileVersionKey) ?? 0) < 2;
    return (
      completed: completed && !needsNewProfile,
      scene: needsNewProfile
          ? (prefs.getInt(sceneKey) ?? 7).clamp(7, 10)
          : (prefs.getInt(sceneKey) ?? 0).clamp(0, 10)
    );
  }

  @override
  Future<void> saveScene(int scene) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setInt(sceneKey, scene.clamp(0, 10))) {
      throw StateError('Onboarding progress could not be saved.');
    }
  }

  @override
  Future<void> complete() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getInt(localStartedAtKey) == null &&
        !await prefs.setInt(
            localStartedAtKey, DateTime.now().millisecondsSinceEpoch)) {
      throw StateError('Local profile date could not be saved.');
    }
    if (!await prefs.setInt(profileVersionKey, 2)) {
      throw StateError('Onboarding profile version could not be saved.');
    }
    if (!await prefs.setBool(completedKey, true)) {
      throw StateError('Onboarding completion could not be saved.');
    }
  }
}
