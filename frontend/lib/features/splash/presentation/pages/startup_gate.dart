import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';
import 'splash_page.dart';

/// Local-only routing while Firebase integration is deferred.
final class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key});
  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

final class _StartupGateState extends ConsumerState<StartupGate> {
  late final Future<String> _destination;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _destination = _resolve();
  }

  Future<String> _resolve() async {
    if (const bool.fromEnvironment('APP_MAINTENANCE_MODE')) {
      return '/maintenance';
    }
    if (const int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 1) <
        const int.fromEnvironment('APP_MIN_BUILD', defaultValue: 0)) {
      return '/force-update';
    }
    try {
      final status = await ref.read(onboardingRepositoryProvider).read();
      return status.completed ? '/main-menu' : '/onboarding';
    } catch (_) {
      return '/onboarding';
    }
  }

  Future<void> _finish() async {
    if (_navigated) return;
    _navigated = true;
    final destination = await _destination;
    if (mounted) context.go(destination);
  }

  @override
  Widget build(BuildContext context) => SplashPage(onFinished: _finish);
}
