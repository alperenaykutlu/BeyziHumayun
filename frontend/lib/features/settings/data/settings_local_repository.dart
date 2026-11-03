import 'package:shared_preferences/shared_preferences.dart';

final class SettingsLocalRepository {
  static const _prefix = 'settings.';

  Future<bool> readBool(String key, bool fallback) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_prefix$key') ?? fallback;
  }

  Future<String> readString(String key, String fallback) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_prefix$key') ?? fallback;
  }

  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool('$_prefix$key', value)) {
      throw StateError('Setting could not be saved: $key');
    }
  }

  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString('$_prefix$key', value)) {
      throw StateError('Setting could not be saved: $key');
    }
  }
}
