import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinyata/core/constants/splash_durations.dart';
import 'package:pinyata/features/splash/presentation/controllers/splash_animation_controller.dart';
import 'package:pinyata/features/splash/presentation/pages/splash_page.dart';
import 'package:pinyata/features/splash/presentation/widgets/splash_first_opened_phase.dart';
import 'package:pinyata/features/splash/presentation/widgets/splash_wipe_mask.dart';

void main() {
  test('Four wipe bands alternate direction and completely erase the group',
      () {
    const size = Size(100, 100);
    for (var band = 0; band < 4; band++) {
      final clip = SnakeWipeClipper(AlwaysStoppedAnimation((band + 0.5) / 4));
      final path = clip.getClip(size);
      final y = band * 25 + 12.5;
      expect(path.contains(Offset(25, y)), band.isOdd);
      expect(path.contains(Offset(75, y)), band.isEven);
      for (var previous = 0; previous < band; previous++) {
        expect(path.contains(Offset(50, previous * 25 + 12.5)), isFalse);
      }
    }
    expect(
        SnakeWipeClipper(const AlwaysStoppedAnimation(1))
            .getClip(size)
            .getBounds(),
        Rect.zero);
  });

  test('Timeline completes phase one at five seconds and holds phase two', () {
    final animation = SplashAnimationController(vsync: const TestVSync());
    animation.configure(false);
    animation.timeline.value = 100 / 6300;
    expect(animation.reveal.value, 0);
    animation.timeline.value = 1600 / 6300;
    expect(animation.reveal.value, 1);
    animation.timeline.value = 4800 / 6300;
    expect(animation.wipe.value, 1);
    expect(animation.second.value, 0);
    animation.timeline.value = 5900 / 6300;
    expect(animation.second.value, 1);
    expect(SplashDurations.total.inMilliseconds - SplashDurations.phaseTwoEnd,
        400);
    animation.dispose();
  });

  for (final reduced in [false, true]) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(768, 1024),
      const Size(844, 390)
    ]) {
      testWidgets('Frontend-only opening at $size, reduced motion $reduced',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: reduced),
            child: const SplashPage(),
          ),
        ));
        await tester.runAsync(() async {
          await precacheImage(const AssetImage('app.png'),
              tester.element(find.byType(SplashPage)));
        });
        await tester.pump();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(SplashFirstOpenedPhase), findsOneWidget);
        final phase = tester.widget<SplashFirstOpenedPhase>(
            find.byType(SplashFirstOpenedPhase));
        expect(phase.animation.timeline.isCompleted, isTrue);
        expect(phase.animation.second.value, 1);
        expect(phase.animation.reducedMotion, reduced);
        // No ProviderScope or Firebase initialization is needed for this page.
      });
    }
  }
}
