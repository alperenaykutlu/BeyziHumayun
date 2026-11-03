import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../../splash/presentation/widgets/splash_background.dart';

final class MenuShell extends StatefulWidget {
  const MenuShell({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;
  @override
  State<MenuShell> createState() => _MenuShellState();
}

final class _MenuShellState extends State<MenuShell>
    with WidgetsBindingObserver {
  bool _active = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) setState(() => _active = state == AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: SplashColors.bgDeep),
        child: Scaffold(
          backgroundColor: SplashColors.bgDeep,
          body: SplashBackground(
              child: SafeArea(
                  bottom: false,
                  child: TickerMode(
                      enabled: _active, child: widget.navigationShell))),
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: SplashColors.bgDeep,
              indicatorColor: SplashColors.gold.withValues(alpha: 0.2),
              iconTheme: WidgetStateProperty.resolveWith((states) =>
                  IconThemeData(
                      color: states.contains(WidgetState.selected)
                          ? SplashColors.goldLight
                          : SplashColors.textMuted)),
              labelTextStyle: WidgetStateProperty.resolveWith((states) =>
                  TextStyle(
                      color: states.contains(WidgetState.selected)
                          ? SplashColors.goldLight
                          : SplashColors.textMuted,
                      fontSize: 11)),
            ),
            child: NavigationBar(
              selectedIndex: widget.navigationShell.currentIndex,
              onDestinationSelected: (index) {
                if (index != widget.navigationShell.currentIndex) {
                  widget.navigationShell.goBranch(index);
                }
              },
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Ana Sayfa'),
                NavigationDestination(
                    icon: Icon(Icons.egg_outlined), label: 'Koleksiyon'),
                NavigationDestination(
                    icon: Icon(Icons.toys_outlined), label: 'Oyuncaklar'),
                NavigationDestination(
                    icon: Icon(Icons.diamond_outlined), label: 'Elmaslar'),
                NavigationDestination(
                    icon: Icon(Icons.person_outline), label: 'Profil'),
              ],
            ),
          ),
        ),
      );
}
