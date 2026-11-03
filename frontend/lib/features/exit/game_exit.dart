import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/splash_colors.dart';
import '../main_menu/presentation/providers/menu_providers.dart';
import '../settings/presentation/providers/settings_provider.dart';

enum ExitStage {
  idle,
  dialogVisible,
  checkingGameState,
  savingProgress,
  preparingExit,
  exitReady,
  error
}

final _exit = NotifierProvider<_ExitController, ExitStage>(_ExitController.new);

class _ExitController extends Notifier<ExitStage> {
  @override
  ExitStage build() => ExitStage.idle;
  bool begin() {
    if (state != ExitStage.idle) return false;
    state = ExitStage.dialogVisible;
    return true;
  }

  void finish() => state = ExitStage.idle;
  Future<void> confirm() async {
    if (state != ExitStage.dialogVisible && state != ExitStage.error) return;
    try {
      state = ExitStage.checkingGameState;
      final db = ref.read(menuDatabaseProvider);
      final uid = ref.read(menuUserIdProvider);
      if (uid != null) await db.readPlayerState(uid);
      state = ExitStage.savingProgress;
      await ref.read(settingsProvider.notifier).waitForPendingWrites();
      // Current game progress and outbox records are already persisted in Drift.
      await db.transaction(db.initialize);
      state = ExitStage.preparingExit;
      state = ExitStage.exitReady;
      await SystemNavigator.pop();
    } catch (_) {
      state = ExitStage.error;
    }
  }
}

bool get supportsGameExit =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> requestGameExit(BuildContext context) async {
  if (!supportsGameExit) return;
  final controller =
      ProviderScope.containerOf(context, listen: false).read(_exit.notifier);
  if (!controller.begin()) return;
  final duration = MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);
  try {
    await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'Oyundan çıkış',
        transitionDuration: duration,
        transitionBuilder: (context, animation, secondary, child) => child
            .animate(autoPlay: false, value: animation.value)
            .fadeIn(duration: 180.ms)
            .scale(
                begin: const Offset(.96, .96),
                end: const Offset(1, 1),
                duration: 180.ms),
        pageBuilder: (_, __, ___) => const _ExitDialog());
  } finally {
    controller.finish();
  }
}

class GameExitButton extends StatelessWidget {
  const GameExitButton({super.key});
  @override
  Widget build(BuildContext context) => supportsGameExit
      ? IconButton(
          tooltip: 'Oyundan çık',
          icon: const Icon(Icons.exit_to_app, color: SplashColors.goldLight),
          onPressed: () => requestGameExit(context))
      : const SizedBox.shrink();
}

class _ExitDialog extends ConsumerWidget {
  const _ExitDialog();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(_exit);
    final ready = stage == ExitStage.dialogVisible || stage == ExitStage.error;
    return PopScope(
        canPop: ready,
        child: Dialog(
            backgroundColor: SplashColors.bgDeep,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: SplashColors.gold)),
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset('eggs/ornitorenk.png',
                      height: 88, cacheWidth: 200, excludeFromSemantics: true),
                  const Text('Oyundan çıkmak istediğine emin misin?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: SplashColors.goldLight,
                          fontSize: 22,
                          fontFamily: 'serif')),
                  const SizedBox(height: 12),
                  const Text(
                      'Macera seni bekliyor! Oyundan çıkarsan bir sonraki ziyaretinde kaldığın yerden devam edebilirsin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: SplashColors.eggCream)),
                  if (stage == ExitStage.error)
                    const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                            'Kayıt veya çıkış tamamlanamadı. Tekrar deneyebilirsin.',
                            style: TextStyle(color: SplashColors.goldLight))),
                  const SizedBox(height: 16),
                  if (ready) ...[
                    FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                            backgroundColor: SplashColors.goldLight,
                            foregroundColor: SplashColors.bgDeep),
                        child: const Text('Oyuna Devam Et')),
                    TextButton(
                        onPressed: ref.read(_exit.notifier).confirm,
                        child: const Text('Oyundan Çık',
                            style: TextStyle(color: SplashColors.eggCream)))
                  ] else
                    const CircularProgressIndicator(
                        semanticsLabel: 'Çıkış hazırlanıyor'),
                ]))));
  }
}
