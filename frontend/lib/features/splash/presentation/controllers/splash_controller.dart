import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/splash_state.dart';
import '../providers/splash_providers.dart';

final splashControllerProvider =
    NotifierProvider<SplashController, SplashState>(SplashController.new);

final class SplashController extends Notifier<SplashState> {
  static const _minimumSplashDuration = Duration(milliseconds: 1800);

  var _started = false;

  @override
  SplashState build() => const SplashState();

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _initialize();
  }

  Future<void> retry() async {
    _started = false;
    state = const SplashState(
      phase: SplashPhase.initializing,
      statusText: 'Yeniden deneniyor…',
    );
    await start();
  }

  Future<void> _initialize() async {
    final startupTimer = Stopwatch()..start();
    try {
      final destination = await ref.read(splashRepositoryProvider).initialize(
        onProgress: (phase, statusText) {
          state = SplashState(phase: phase, statusText: statusText);
        },
      );
      final remaining = _minimumSplashDuration - startupTimer.elapsed;
      if (remaining > Duration.zero) await Future<void>.delayed(remaining);
      state = SplashState(
        phase: SplashPhase.completed,
        statusText: 'Hazır!',
        destination: destination,
      );
    } catch (error, stackTrace) {
      ref.read(appLoggerProvider).e(
            'Splash initialization failed.',
            error: error,
            stackTrace: stackTrace,
          );
      state = const SplashState(
        phase: SplashPhase.error,
        statusText: 'Başlangıç tamamlanamadı.',
        errorMessage:
            'Firebase başlatılamadı. Firebase yapılandırmasını kontrol edip tekrar dene.',
      );
    }
  }
}
