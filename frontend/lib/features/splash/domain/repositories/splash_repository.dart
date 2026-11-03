import '../entities/splash_state.dart';

abstract interface class SplashRepository {
  Future<StartupDestination> initialize({
    required void Function(SplashPhase phase, String statusText) onProgress,
  });
}
