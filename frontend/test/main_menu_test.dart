import 'dart:async';
import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pinyata/core/database/app_database.dart';
import 'package:pinyata/features/main_menu/data/menu_local_repository.dart';
import 'package:pinyata/features/main_menu/domain/menu_repository.dart';
import 'package:pinyata/features/main_menu/domain/menu_snapshot.dart';
import 'package:pinyata/features/main_menu/presentation/providers/menu_providers.dart';
import 'package:pinyata/features/main_menu/presentation/pages/main_menu_page.dart';
import 'package:pinyata/features/main_menu/presentation/pages/menu_shell.dart';
import 'package:pinyata/features/main_menu/presentation/pages/menu_module_page.dart';
import 'package:pinyata/features/main_menu/presentation/widgets/menu_status.dart';

class TestMenuRepository implements MenuRepository {
  TestMenuRepository(this.snapshot);
  final MenuSnapshot snapshot;
  bool fail = false;
  Completer<MenuSnapshot>? pending;
  int calls = 0;
  @override
  Future<MenuSnapshot> load(String? uid) async {
    calls++;
    if (fail) throw StateError('storage unavailable');
    return pending == null ? snapshot : pending!.future;
  }
}

class TestGameEntry implements GameEntry {
  int calls = 0;
  final ready = Completer<String>();
  @override
  Future<String> resumeOrStart(String userId) {
    calls++;
    return ready.future;
  }
}

final fixture = <String, dynamic>{
  'profile': {'uid': 'player-a', 'displayName': 'Gezgin', 'ageGroup': '16+'},
  'eggProgress': {
    'currentEggId': 'egg-a',
    'eggTypeId': 'anka',
    'difficultyId': 'altin',
    'tapCount': 3,
    'tapRequirement': 8,
    'currentCrackStage': 1,
    'currentCycleEggCount': 26,
    'cycleNumber': 2
  },
  'wallet': {'balance': 125},
  'collection': {'completedEggs': 25, 'totalEggsBroken': 125, 'cycleNumber': 2},
  'rewardEligibility': {'availableFreeToys': 1, 'claimedAreaUnlocks': 12},
  'unreadNotificationCount': 2,
};

void main() {
  test(
      'Cache scopes data by account and never fills missing sections with invented values',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.cacheDashboard(
        'player-a', jsonEncode(fixture), DateTime(2026, 11, 1));
    final repo = MenuLocalRepository(db);
    expect((await repo.load(null)).wallet, isNull);
    expect((await repo.load('player-b')).wallet, isNull);
    final snapshot = await repo.load('player-a');
    expect(snapshot.wallet?['balance'], 125);
    expect(snapshot.collection?['completedEggs'], 25);
    expect(snapshot.toys?['unlockedToyCount'], isNull);
    await db.cacheDashboard('player-b', jsonEncode(fixture), DateTime(2026));
    await expectLater(repo.load('player-b'), throwsFormatException);
  });

  test('A malformed wallet leaves egg and profile readable', () {
    final snapshot = MenuSnapshot.fromJson({
      ...fixture,
      'wallet': {'balance': -10}
    }, DateTime(2026));
    expect(snapshot.wallet, isNull);
    expect(snapshot.issues, contains('wallet'));
    expect(snapshot.egg?['tapCount'], 3);
    expect(snapshot.profile?['uid'], 'player-a');
    final noCollection = MenuSnapshot.fromJson(
        {'eggProgress': fixture['eggProgress']}, DateTime(2026));
    expect(noCollection.collection, isNull);
  });

  Future<void> mount(
    WidgetTester tester,
    TestMenuRepository repository, {
    Size size = const Size(390, 844),
    double scale = 1,
    String? uid,
    TestGameEntry? game,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(initialLocation: '/home', routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) => MenuShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, state) => const MainMenuPage())
          ]),
          for (final tab in ['collection', 'toys', 'diamonds', 'profile'])
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/$tab',
                  builder: (_, state) => MenuModulePage(module: tab))
            ]),
        ],
      ),
      GoRoute(
          path: '/authentication',
          builder: (_, state) =>
              const Scaffold(body: Text('auth destination'))),
      GoRoute(
          path: '/game/session-a',
          builder: (_, state) => const Scaffold(body: Text('active session'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          menuRepositoryProvider.overrideWithValue(repository),
          menuUserIdProvider.overrideWithValue(uid),
          if (game != null) gameEntryProvider.overrideWithValue(game),
        ],
        child: MaterialApp.router(
            routerConfig: router,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    disableAnimations: true,
                    textScaler: TextScaler.linear(scale)),
                child: child!))));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Empty menu does not invent wallet or progress; all five tabs are reachable',
      (tester) async {
    final repo = TestMenuRepository(const MenuSnapshot());
    await mount(tester, repo);
    expect(find.text('Elmas  —'), findsOneWidget);
    expect(find.text('25 / 100'), findsNothing);
    for (final label in [
      'Koleksiyon',
      'Oyuncaklar',
      'Elmaslar',
      'Profil',
      'Ana Sayfa'
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(repo.calls, 1);
    await tester.ensureVisible(find.text('Maceraya Başla'));
    await tester.tap(find.text('Maceraya Başla'));
    await tester.pumpAndSettle();
    expect(find.text('auth destination'), findsOneWidget);
  });

  for (final size in [const Size(320, 568), const Size(900, 1100)]) {
    testWidgets('Cached dashboard is responsive at $size with large text',
        (tester) async {
      await mount(
          tester,
          TestMenuRepository(
              MenuSnapshot.fromJson(fixture, DateTime(2026, 11, 1))),
          size: size,
          scale: 1.6,
          uid: 'player-a');
      expect(find.text('125 elmas'), findsOneWidget);
      expect(find.text('3 / 8 dokunuş · %38'), findsOneWidget);
      expect(find.text('25 / 100'), findsOneWidget);
      expect(find.text('Son kayıtta 1 ücretsiz oyuncak hakkı'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Loading and storage failure remain usable', (tester) async {
    final repo = TestMenuRepository(const MenuSnapshot())
      ..pending = Completer<MenuSnapshot>();
    await mount(tester, repo);
    expect(find.byType(MenuSkeleton), findsOneWidget);
    repo.pending!.completeError(StateError('disk unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıtların okunamadı. Tekrar deneyebilirsin.'),
        findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Continue opens the existing session once and refreshes on return',
      (tester) async {
    final game = TestGameEntry();
    final repo =
        TestMenuRepository(MenuSnapshot.fromJson(fixture, DateTime(2026)));
    await mount(tester, repo, uid: 'player-a', game: game);
    await tester.ensureVisible(find.text('Oyuna Devam Et'));
    await tester.tap(find.text('Oyuna Devam Et'));
    await tester.tap(find.text('Oyuna Devam Et'));
    await tester.pump();
    expect(game.calls, 1);
    game.ready.complete('/game/session-a');
    await tester.pumpAndSettle();
    expect(find.text('active session'), findsOneWidget);
    final context = tester.element(find.text('active session'));
    GoRouter.of(context).pop();
    await tester.pumpAndSettle();
    expect(repo.calls, 2);
  });
}
