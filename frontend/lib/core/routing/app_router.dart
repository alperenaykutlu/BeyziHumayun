import '../../features/order_form/presentation/order_form_page.dart';
import '../../features/exit/game_exit.dart';
import '../../features/egg_collection/egg_museum.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/pages/startup_gate.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/main_menu/presentation/pages/main_menu_page.dart';
import '../../features/main_menu/presentation/pages/menu_module_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/settings_section_page.dart';
import '../../features/settings/presentation/pages/settings_aux_pages.dart';
import '../../features/toys/presentation/toy_catalog_page.dart';
import '../../features/statistics/presentation/statistics_page.dart';
import 'menu_route_observer.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  observers: [menuRouteObserver],
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) =>
          const _BackGuard(stayAtRoot: true, child: StartupGate()),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        child: _BackGuard(
            stayAtRoot: true,
            child: OnboardingPage(
                replay: state.uri.queryParameters['replay'] == '1')),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    ),
    GoRoute(
      path: '/authentication',
      builder: (context, state) =>
          const _BackGuard(child: StartupDestinationPage(title: 'Giriş yap')),
    ),
    GoRoute(
      path: '/profile-setup',
      builder: (context, state) => const _BackGuard(
          child: StartupDestinationPage(title: 'Profilini oluştur')),
    ),
    GoRoute(
      path: '/age-selection',
      builder: (context, state) => const _BackGuard(
          child: StartupDestinationPage(title: 'Yaş grubunu seç')),
    ),
    GoRoute(
      path: '/data-preparation',
      builder: (context, state) => const _BackGuard(
          child: StartupDestinationPage(title: 'Oyun hazırlanıyor')),
    ),
    GoRoute(
        path: '/main-menu',
        builder: (context, state) => const _BackGuard(
            stayAtRoot: true, confirmExit: true, child: MainMenuPage())),
    GoRoute(
        path: '/egg-collection',
        builder: (context, state) => const _BackGuard(child: EggMuseum())),
    GoRoute(
        path: '/order-form/:slot',
        redirect: (context, state) {
          final slot = int.tryParse(state.pathParameters['slot'] ?? '');
          return slot == null || slot < 1 || slot > 1000 ? '/toys' : null;
        },
        builder: (context, state) => _BackGuard(
            child:
                OrderFormPage(slot: int.parse(state.pathParameters['slot']!)))),
    GoRoute(path: '/home', redirect: (context, state) => '/main-menu'),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey, child: const _BackGuard(child: SettingsPage())),
      routes: [
        GoRoute(
          path: 'purchase-history',
          builder: (context, state) => const PurchaseHistoryPage(),
        ),
        GoRoute(
          path: 'delete-account',
          builder: (context, state) => const DeleteAccountPage(),
        ),
        GoRoute(
          path: ':section',
          builder: (context, state) => SettingsSectionPage(
              section: state.pathParameters['section'] ?? ''),
        ),
      ],
    ),
    GoRoute(
        path: '/collection', redirect: (context, state) => '/egg-collection'),
    GoRoute(
      path: '/toys',
      pageBuilder: (context, state) => NoTransitionPage<void>(
        key: state.pageKey,
        child: const _BackGuard(child: ToyCatalogPage()),
      ),
    ),
    for (final entry in {
      '/game': 'game',
      '/profile': 'profile',
      '/diamonds': 'diamonds',
    }.entries)
      GoRoute(
          path: entry.key,
          pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: _BackGuard(child: MenuDetailPage(module: entry.value)))),
    GoRoute(
      path: '/statistics',
      pageBuilder: (context, state) => NoTransitionPage<void>(
        key: state.pageKey,
        child: const _BackGuard(child: StatisticsPage()),
      ),
    ),
    for (final entry in {
      '/rewards': 'rewards',
      '/notifications': 'notifications',
      '/diamond-history': 'history'
    }.entries)
      GoRoute(
          path: entry.key,
          pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: _BackGuard(child: MenuDetailPage(module: entry.value)))),
    GoRoute(
      path: '/maintenance',
      builder: (context, state) => const _BackGuard(
          stayAtRoot: true,
          child: StartupDestinationPage(title: 'Kısa bir mola')),
    ),
    GoRoute(
      path: '/force-update',
      builder: (context, state) => const _BackGuard(
          stayAtRoot: true,
          child: StartupDestinationPage(title: 'Güncelleme gerekli')),
    ),
  ],
);

class _BackGuard extends StatelessWidget {
  const _BackGuard(
      {required this.child, this.stayAtRoot = false, this.confirmExit = false});
  final Widget child;
  final bool stayAtRoot;
  final bool confirmExit;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (confirmExit && supportsGameExit) {
            requestGameExit(context);
          } else if (!stayAtRoot) {
            context.go('/main-menu');
          }
        },
        child: child,
      );
}

final class StartupDestinationPage extends StatelessWidget {
  const StartupDestinationPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🥚', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                    'Bu ekran sonraki geliştirme adımında hazırlanacak.'),
              ],
            ),
          ),
        ),
      );
}
