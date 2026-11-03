import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../routing/app_router.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';

class GameMusic extends ConsumerStatefulWidget {
  const GameMusic({required this.child, super.key});
  final Widget child;
  @override
  ConsumerState<GameMusic> createState() => _GameMusicState();
}

class _GameMusicState extends ConsumerState<GameMusic>
    with WidgetsBindingObserver {
  final _player = AudioPlayer();
  bool _active = true;
  bool _started = false;
  bool _ready = false;
  Future<void> _queue = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appRouter.routerDelegate.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted) return;
    final path = appRouter.routeInformationProvider.value.uri.path;
    if (path == '/main-menu') _started = true;
    if (path == '/splash' || path == '/onboarding') _started = false;
    final settings = ref.read(settingsProvider).asData?.value;
    final play = _started &&
        _active &&
        settings != null &&
        settings.enabled('masterSound') &&
        settings.enabled('backgroundMusic');
    _queue = _queue.then((_) async {
      if (!mounted) return;
      if (!play) {
        if (_player.playing) await _player.pause();
      } else {
        if (!_ready) {
          await _player.setLoopMode(LoopMode.one);
          await _player.setAsset('music/game.mp3');
          await _player.setVolume(.5);
          _ready = true;
        }
        if (mounted && !_player.playing) unawaited(_player.play());
      }
    }).catchError((Object error) {
      debugPrint('Müzik yüklenemedi: $error');
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _update();
  }

  @override
  void dispose() {
    appRouter.routerDelegate.removeListener(_update);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_queue.whenComplete(() => _player.dispose()));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (_, __) => _update());
    return widget.child;
  }
}
