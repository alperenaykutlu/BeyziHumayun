import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/splash_state.dart';
import '../../domain/repositories/splash_repository.dart';

final class SplashRepositoryImpl implements SplashRepository {
  const SplashRepositoryImpl({
    required AppDatabase database,
    required Logger logger,
  })  : _database = database,
        _logger = logger;

  final AppDatabase _database;
  final Logger _logger;

  static const _maintenanceMode = bool.fromEnvironment(
    'APP_MAINTENANCE_MODE',
    defaultValue: false,
  );
  static const _minimumBuild = int.fromEnvironment(
    'APP_MIN_BUILD',
    defaultValue: 0,
  );
  static const _currentBuild = int.fromEnvironment(
    'APP_BUILD_NUMBER',
    defaultValue: 1,
  );

  @override
  Future<StartupDestination> initialize({
    required void Function(SplashPhase phase, String statusText) onProgress,
  }) async {
    onProgress(SplashPhase.initializing, 'Başlangıç hazırlanıyor…');

    onProgress(SplashPhase.loadingFirebase, 'Güvenli bağlantı hazırlanıyor…');
    final firebaseInitialization = _initializeFirebase();

    onProgress(SplashPhase.loadingDatabase, 'Oyun verileri açılıyor…');
    await Future.wait([
      firebaseInitialization,
      _database.initialize(),
    ]);

    final preferences = await SharedPreferences.getInstance();
    final onboardingComplete =
        preferences.getBool('onboarding.completed') ?? false;

    onProgress(SplashPhase.checkingAuthentication, 'Oturum kontrol ediliyor…');
    final user = FirebaseAuth.instance.currentUser;

    if (_maintenanceMode) return StartupDestination.maintenance;
    if (_currentBuild < _minimumBuild) return StartupDestination.forceUpdate;
    if (!onboardingComplete) return StartupDestination.onboarding;
    if (user == null) return StartupDestination.authentication;

    onProgress(SplashPhase.loadingPlayerData, 'Oyuncu bilgileri yükleniyor…');
    final localPlayer = await _database.readPlayerState(user.uid);

    onProgress(SplashPhase.syncingData, 'Son kayıtlar eşitleniyor…');
    final playerData = await _loadPlayerData(user.uid, localPlayer);

    if (playerData == null) return StartupDestination.profileSetup;

    final ageGroup = playerData['ageGroup'];
    if (ageGroup is! String || ageGroup.trim().isEmpty) {
      return StartupDestination.ageSelection;
    }

    if (await _database.getQuestionCount() == 0) {
      return StartupDestination.dataPreparation;
    }
    return StartupDestination.home;
  }

  Future<void> _initializeFirebase() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();

    // Do this immediately after Firebase Core and before any other service
    // initialization. Analytics remains opt-in in this application.
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
    } catch (error, stackTrace) {
      _logger.w(
        'Analytics is unavailable during startup.',
        error: error,
        stackTrace: stackTrace,
      );
    }

    // Touch the core services during startup so configuration failures are
    // caught here instead of later in an unrelated screen.
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    _logger.d(
      'Firebase Auth and Firestore prepared for ${auth.app.name} '
      '(${firestore.app.name}).',
    );
  }

  Future<Map<String, Object?>?> _loadPlayerData(
    String userId,
    Map<String, Object?>? localPlayer,
  ) async {
    final reference = FirebaseFirestore.instance.collection('users').doc(userId);
    try {
      final snapshot = await reference
          .get(const GetOptions(source: Source.serverAndCache))
          .timeout(const Duration(seconds: 4));
      final data = snapshot.data();
      if (data == null) return null;
      await _cachePlayer(userId, data);
      return data;
    } catch (error, stackTrace) {
      _logger.w(
        'Player sync unavailable; trying local data.',
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      final snapshot = await reference.get(
        const GetOptions(source: Source.cache),
      );
      final data = snapshot.data();
      if (data != null) {
        await _cachePlayer(userId, data);
        return data;
      }
    } catch (error, stackTrace) {
      _logger.d(
        'No cached Firestore player profile is available.',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return localPlayer;
  }

  Future<void> _cachePlayer(String userId, Map<String, Object?> data) =>
      _database.cachePlayerState(
        userId: userId,
        displayName:
            data['displayName'] is String ? data['displayName'] as String : null,
        ageGroup: data['ageGroup'] is String ? data['ageGroup'] as String : null,
      );
}
