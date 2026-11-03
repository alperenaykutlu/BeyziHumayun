import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_local_repository.dart';

const settingsDefaults = <String, bool>{
  'masterSound': true,
  'backgroundMusic': true,
  'soundEffects': true,
  'voiceGuidance': false,
  'haptics': true,
  'reducedMotion': false,
  'autoNextQuestion': true,
  'questionTransitions': true,
  'showHints': true,
  'tutorials': true,
  'gameReminders': false,
  'rewardNotifications': true,
  'orderNotifications': true,
  'systemAnnouncements': true,
};

final class SettingsState {
  const SettingsState({
    required this.flags,
    required this.themeMode,
    required this.language,
  });

  final Map<String, bool> flags;
  final String themeMode;
  final String language;

  bool enabled(String key) => flags[key] ?? settingsDefaults[key] ?? false;

  SettingsState withFlag(String key, bool value) => SettingsState(
        flags: {...flags, key: value},
        themeMode: themeMode,
        language: language,
      );

  SettingsState withTheme(String value) => SettingsState(
        flags: flags,
        themeMode: value,
        language: language,
      );
}

final settingsRepositoryProvider =
    Provider<SettingsLocalRepository>((ref) => SettingsLocalRepository());

final settingsProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
        SettingsController.new);

final class SettingsController extends AsyncNotifier<SettingsState> {
  Future<void> _writes = Future<void>.value();
  int _failedWrites = 0;
  Future<void> waitForPendingWrites() async {
    final before = _failedWrites;
    await _writes;
    if (before != _failedWrites) {
      throw StateError('Bekleyen tercih kaydedilemedi.');
    }
  }

  final Map<String, int> _revisions = {};

  @override
  Future<SettingsState> build() async {
    final repository = ref.read(settingsRepositoryProvider);
    final flags = <String, bool>{};
    for (final entry in settingsDefaults.entries) {
      flags[entry.key] = await repository.readBool(entry.key, entry.value);
    }
    return SettingsState(
      flags: flags,
      themeMode: await repository.readString('themeMode', 'system'),
      language: await repository.readString('language', 'tr'),
    );
  }

  Future<bool> setFlag(String key, bool value) async {
    if (!settingsDefaults.containsKey(key)) return false;
    final current = state.value ?? await future;
    final previous = current.enabled(key);
    final revision =
        _revisions.update(key, (old) => old + 1, ifAbsent: () => 1);
    state = AsyncData(current.withFlag(key, value));
    return _enqueue(
      () => ref.read(settingsRepositoryProvider).saveBool(key, value),
      onFailure: () {
        if (_revisions[key] == revision && state.value != null) {
          state = AsyncData(state.value!.withFlag(key, previous));
        }
      },
    );
  }

  Future<bool> setTheme(String value) async {
    if (!const {'system', 'light', 'dark'}.contains(value)) return false;
    final current = state.value ?? await future;
    final previous = current.themeMode;
    final revision =
        _revisions.update('themeMode', (old) => old + 1, ifAbsent: () => 1);
    state = AsyncData(current.withTheme(value));
    return _enqueue(
      () => ref.read(settingsRepositoryProvider).saveString('themeMode', value),
      onFailure: () {
        if (_revisions['themeMode'] == revision && state.value != null) {
          state = AsyncData(state.value!.withTheme(previous));
        }
      },
    );
  }

  Future<bool> _enqueue(Future<void> Function() save,
      {required void Function() onFailure}) async {
    var saved = true;
    _writes = _writes.then((_) async {
      try {
        await save();
      } catch (error, stackTrace) {
        _failedWrites++;
        saved = false;
        developer.log('Ayar kaydedilemedi.',
            name: 'pinyata.settings', error: error, stackTrace: stackTrace);
        onFailure();
      }
    });
    await _writes;
    return saved;
  }
}

