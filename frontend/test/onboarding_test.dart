import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pinyata/features/onboarding/data/onboarding_local_repository.dart';
import 'package:pinyata/features/onboarding/domain/onboarding_repository.dart';
import 'package:pinyata/features/onboarding/presentation/controllers/onboarding_flow_controller.dart';
import 'package:pinyata/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:pinyata/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:pinyata/features/onboarding/presentation/scenes/egg_break_scene.dart';
import 'package:pinyata/features/onboarding/presentation/scenes/puzzle_scene.dart';
import 'package:pinyata/features/onboarding/presentation/scenes/diamond_scene.dart';
import 'package:pinyata/features/onboarding/presentation/scenes/province_scene.dart';
import 'package:pinyata/features/onboarding/presentation/scenes/toy_reward_scene.dart';
import 'package:pinyata/features/splash/presentation/pages/startup_gate.dart';
import 'package:pinyata/core/theme/splash_colors.dart';

class MemoryRepository implements OnboardingRepository {
  bool completed = false;
  int scene = 0;
  int writes = 0;
  bool fail = false;
  Completer<void>? pending;
  @override
  Future<({bool completed, int scene})> read() async =>
      (completed: completed, scene: scene);
  @override
  Future<void> saveScene(int value) async {
    if (fail) throw StateError('disk');
    if (pending != null) await pending!.future;
    scene = value;
  }

  @override
  Future<void> complete() async {
    writes++;
    if (pending != null) await pending!.future;
    if (fail) throw StateError('disk');
    completed = true;
  }
}

void main() {
  test(
      'Local preferences preserve resume and completion without touching economy',
      () async {
    SharedPreferences.setMockInitialValues({'diamonds': 25});
    final repo = OnboardingLocalRepository();
    await repo.saveScene(3);
    expect((await repo.read()).scene, 3);
    await repo.complete();
    expect((await repo.read()).completed, isTrue);
    expect((await SharedPreferences.getInstance()).getInt('diamonds'), 25);
  });

  test(
      'Pending scene writes and completion cannot be duplicated; failures retry',
      () async {
    final repo = MemoryRepository();
    final flow = OnboardingFlowController(repo);
    await flow.load();
    repo.pending = Completer<void>();
    final first = flow.moveTo(1);
    await flow.moveTo(2);
    expect(flow.currentScene, 0);
    flow.settle();
    expect(flow.transitionLocked, isTrue);
    repo.pending!.complete();
    await first;
    repo.pending = null;
    flow.settle();
    expect(flow.currentScene, 1);
    await flow.moveTo(6);
    flow.settle();
    repo.fail = true;
    expect(await flow.finish(), isFalse);
    expect(flow.error, isNotNull);
    repo.fail = false;
    repo.pending = Completer<void>();
    final finish = flow.finish();
    expect(await flow.finish(), isFalse);
    repo.pending!.complete();
    expect(await finish, isTrue);
    expect(repo.writes, 2);
    flow.dispose();
  });

  Future<void> mount(
    WidgetTester tester,
    MemoryRepository repo, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool reduced = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(
      overrides: [onboardingRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  disableAnimations: reduced,
                  textScaler: TextScaler.linear(scale)),
              child: child!),
          home: const OnboardingPage()),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> nextScene(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('Seven informational scenes advance without gameplay actions',
      (tester) async {
    final repo = MemoryRepository();
    await mount(tester, repo);
    expect(find.text('7–12'), findsOneWidget);
    expect(find.text('12–16'), findsOneWidget);
    expect(find.text('16+'), findsOneWidget);
    expect(find.text('Her yaş kategorisinde kolay, orta ve zor seviyeler.'),
        findsOneWidget);
    expect(find.text('Devam et'), findsNothing);
    await nextScene(tester);
    expect(find.byType(EggBreakScene), findsOneWidget);
    for (final egg in EggBreakScene.eggs) {
      expect(find.textContaining(egg.$1), findsWidgets);
    }
    expect(find.text('Bronz → Gümüş → Altın → Elmas → Nadir → Yekta'),
        findsOneWidget);
    await nextScene(tester);
    expect(find.byType(PuzzleScene), findsOneWidget);
    for (final label in [
      'Matematiksel işlemler',
      'Bilgi soruları',
      'Wordle',
      'Karışık harfler',
      'Şıklı sorular'
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await nextScene(tester);
    expect(find.byType(DiamondScene), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.textContaining('3 elmasla geri dön'), findsOneWidget);
    expect(find.textContaining('reklam', findRichText: true), findsNothing);
    expect(find.textContaining('₺'), findsNothing);
    await nextScene(tester);
    expect(find.byType(ProvinceScene), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(
        find.textContaining('81 şehir · 100 yumurtalık döngü'), findsOneWidget);
    await nextScene(tester);
    expect(find.byType(ToyRewardScene), findsOneWidget);
    expect(find.textContaining('satın al'), findsNothing);
    await nextScene(tester);
    expect(find.text('Maceraya Başla'), findsNothing);
    expect(find.text('1000. yumurtada büyük ödülü kap!'), findsOneWidget);
    expect(repo.scene, 6);
    expect(repo.completed, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Scene darkens before the next scene appears', (tester) async {
    final repo = MemoryRepository();
    await mount(tester, repo);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 150));
    final overlay =
        tester.widgetList<ColoredBox>(find.byType(ColoredBox)).where(
              (box) =>
                  box.color.a > 0 &&
                  box.color.a < 1 &&
                  box.color.withValues(alpha: 1) == SplashColors.bgDeep,
            );
    expect(overlay, isNotEmpty);
    expect(find.byType(EggBreakScene), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(find.byType(EggBreakScene), findsOneWidget);
    await tester.pumpAndSettle();
  });

  for (final size in [const Size(320, 568), const Size(768, 1024)]) {
    testWidgets('Every scene fits $size with enlarged text and reduced motion',
        (tester) async {
      for (var scene = 0; scene < 7; scene++) {
        await tester.pumpWidget(const SizedBox.shrink());
        final repo = MemoryRepository()..scene = scene;
        await mount(tester, repo, size: size, scale: 1.6);
        expect(tester.takeException(), isNull, reason: 'scene $scene');
      }
    });
  }

  for (final completed in [false, true]) {
    testWidgets(
        'Splash waits for animation, then routes using local completion $completed',
        (tester) async {
      final repo = MemoryRepository()..completed = completed;
      final router = GoRouter(initialLocation: '/splash', routes: [
        GoRoute(path: '/splash', builder: (_, state) => const StartupGate()),
        GoRoute(
            path: '/onboarding',
            builder: (_, state) => const Text('onboarding destination')),
        GoRoute(
            path: '/authentication',
            builder: (_, state) => const Text('auth destination')),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [onboardingRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: router),
      ));
      await tester.runAsync(() => precacheImage(const AssetImage('app.png'),
          tester.element(find.byType(StartupGate))));
      await tester.pump();
      expect(find.byType(StartupGate), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
          find.text(completed ? 'auth destination' : 'onboarding destination'),
          findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  }

  testWidgets('Seven five-second scenes persist completion and open auth',
      (tester) async {
    final repo = MemoryRepository();
    final router = GoRouter(initialLocation: '/onboarding', routes: [
      GoRoute(
          path: '/onboarding', builder: (_, state) => const OnboardingPage()),
      GoRoute(
          path: '/authentication',
          builder: (_, state) => const Text('auth destination')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [onboardingRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
    for (var scene = 0; scene < 7; scene++) {
      await nextScene(tester);
    }
    expect(repo.completed, isTrue);
    expect(repo.writes, 1);
    expect(find.text('auth destination'), findsOneWidget);
  });
}
