import 'package:flutter/foundation.dart';
import '../../domain/onboarding_repository.dart';

enum ScenePhase { entering, interactive, exiting, completed }

/// Presentation navigation only: no game, balance or reward operations.
final class OnboardingFlowController extends ChangeNotifier {
  OnboardingFlowController(this.repository);
  final OnboardingRepository repository;
  int currentScene = 0;
  ScenePhase scenePhase = ScenePhase.entering;
  bool transitionLocked = true;
  bool isReducedMotion = false;
  bool onboardingCompleted = false;
  bool loading = true;
  bool saving = false;
  bool _replay = false;
  bool _disposed = false;
  String? error;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load({bool replay = false}) async {
    _replay = replay;
    currentScene = 0;
    try {
      final progress = await repository.read();
      if (_disposed) return;
      onboardingCompleted = progress.completed;
      if (!replay) currentScene = progress.completed ? 10 : progress.scene;
    } catch (_) {
      error = 'Tanıtım kaydı okunamadı. Başlangıçtan devam edebilirsin.';
    }
    if (_disposed) return;
    loading = false;
    transitionLocked = false;
    scenePhase = ScenePhase.interactive;
    _emit();
  }

  void settle() {
    if (!transitionLocked ||
        loading ||
        saving ||
        scenePhase != ScenePhase.entering) {
      return;
    }
    transitionLocked = false;
    scenePhase = ScenePhase.interactive;
    _emit();
  }

  Future<void> moveTo(int scene) async {
    if (transitionLocked ||
        saving ||
        scene < 0 ||
        scene > (_replay ? 6 : 10) ||
        scene == currentScene) {
      return;
    }
    transitionLocked = true;
    error = null;
    scenePhase = ScenePhase.exiting;
    _emit();
    try {
      if (!_replay) await repository.saveScene(scene);
      if (_disposed) return;
      currentScene = scene;
      scenePhase = ScenePhase.entering;
      if (isReducedMotion) {
        transitionLocked = false;
        scenePhase = ScenePhase.interactive;
      }
    } catch (_) {
      error = 'İlerleme kaydedilemedi. Lütfen tekrar dene.';
      transitionLocked = false;
      scenePhase = ScenePhase.interactive;
    }
    _emit();
  }

  Future<bool> finish() async {
    if (_replay || saving || transitionLocked || onboardingCompleted) return false;
    saving = true;
    transitionLocked = true;
    error = null;
    _emit();
    try {
      await repository.complete();
      if (_disposed) return false;
      onboardingCompleted = true;
      scenePhase = ScenePhase.completed;
      return true;
    } catch (_) {
      error = 'Tercihin kaydedilemedi. Maceraya Başla ile tekrar dene.';
      return false;
    } finally {
      saving = false;
      transitionLocked = false;
      _emit();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
