import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/splash_colors.dart';
import '../../../splash/presentation/widgets/splash_background.dart';
import '../../data/onboarding_profile_store.dart';
import '../../data/play_games_profile_connector.dart';
import '../controllers/onboarding_flow_controller.dart';
import '../providers/onboarding_providers.dart';
import '../scenes/welcome_scene.dart';
import '../scenes/egg_break_scene.dart';
import '../scenes/puzzle_scene.dart';
import '../scenes/diamond_scene.dart';
import '../scenes/province_scene.dart';
import '../scenes/toy_reward_scene.dart';
import '../scenes/adventure_start_scene.dart';
import '../scenes/profile_scenes.dart';
import '../widgets/onboarding_progress_ornament.dart';

final class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({this.replay = false, super.key});

  final bool replay;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

final class _OnboardingPageState extends ConsumerState<OnboardingPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const _sceneDuration = Duration(seconds: 5);
  static const _fadeDuration = Duration(milliseconds: 300);

  late final OnboardingFlowController flow;
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: _fadeDuration,
  );
  final _scroll = ScrollController();
  Timer? _sceneTimer;
  DateTime? _timerStartedAt;
  Duration _remaining = _sceneDuration;
  bool _active = true;
  bool _advancing = false;
  bool _navigated = false;
  bool _eggImagesPrepared = false;
  final _profileStore = OnboardingProfileStore();
  final PlayGamesProfileConnector _playGames = DemoPlayGamesProfileConnector();
  int _age = 18;
  final Set<String> _interests = {};
  String? _demoPlayerName;
  String? _selectionError;
  bool _choiceBusy = false;

  static const names = [
    'Büyülü Saraya Hoş Geldin',
    'Yumurtaları Tanı',
    'Bilmece Dünyası',
    'Elmasların Gücü',
    '81 Şehirlik Yolculuk',
    'Hümayun Oyuncak Hazinesi',
    'Macerana Başla',
    'Kaç Yaşındasın?',
    'Nelerden Hoşlanırsın?',
    'Seni Tanıyalım',
    'Play Games Profili',
  ];
  static const titles = [
    'Bir Yumurta,\nBinbir Sürpriz!',
    'Yumurtaları\nKeşfet!',
    'Beş Farklı\nBilmece!',
    '25 Elmasla\nMaceraya Başla!',
    '81 Şehir,\n100 Yumurta!',
    '100 Yumurta,\nBir Oyuncak Seçimi!',
    'Hümayun Macerası\nSeni Bekliyor!',
    'Kaç Yaşındasın?',
    'Hangi Hediyeler\nSeni Heyecanlandırır?',
    'Cinsiyetin Nedir?',
    'Oyuncu Profilin\nHazır Olsun!',
  ];
  static const descriptions = [
    'Bulmaca çözerek oyun oyna, keşfet ve biriktir.',
    'Yedi yumurta türü ve altı zorluk kademesi seni bekliyor.',
    'Yumurta kırıldıktan sonra beş farklı bilmece türünden biri gelir.',
    'Elmasların özel anlarda yardımına koşar. Onları dikkatli kullan!',
    'İlk 81 yumurtada 81 şehrin konseptini keşfet; bu yolculuk her 100 yumurtada tekrarlanır.',
    '100 yumurtalık yolculuğu tamamlayıp oyuncak seçme hakkını keşfet.',
    'Son hedefte seni büyük bir sürpriz bekliyor.',
    'Sana uygun oyuncakları göstermek için yaşını seç.',
    'Sevdiğin şeyleri seç; bulutlar gökyüzüne yükselsin.',
    'Sana nasıl hitap edeceğimizi seç.',
    'Play Games bağlantısı için son hazırlık. Şimdilik demo profille devam edebilirsin.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    flow = OnboardingFlowController(ref.read(onboardingRepositoryProvider));
    unawaited(_load());
  }

  Future<void> _load() async {
    await flow.load(replay: widget.replay);
    try {
      final profile = await _profileStore.read();
      _age = profile.age;
      _interests.addAll(profile.interests);
    } catch (_) {
      // The choice screens remain usable if local preferences are unavailable.
    }
    if (mounted) {
      setState(() {});
      _startScene();
    }
  }

  void _startScene() {
    if (!mounted || !_active || _navigated || _advancing || flow.loading) {
      return;
    }
    _sceneTimer?.cancel();
    if (flow.currentScene >= 7) {
      if (flow.currentScene == 8 && _interests.isNotEmpty && !_choiceBusy) {
        _timerStartedAt = DateTime.now();
        _sceneTimer = Timer(_remaining, _continueFromInterests);
      }
      return;
    }
    _timerStartedAt = DateTime.now();
    _sceneTimer = Timer(_remaining, () => unawaited(_advance()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_active || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (end > 0 && !MediaQuery.disableAnimationsOf(context)) {
        unawaited(_scroll.animateTo(
          end,
          duration: _remaining > const Duration(milliseconds: 500)
              ? _remaining - const Duration(milliseconds: 500)
              : _remaining,
          curve: Curves.linear,
        ));
      }
    });
  }

  void _pauseScene() {
    _sceneTimer?.cancel();
    _sceneTimer = null;
    if (_timerStartedAt != null) {
      final elapsed = DateTime.now().difference(_timerStartedAt!);
      _remaining = elapsed >= _remaining ? Duration.zero : _remaining - elapsed;
      _timerStartedAt = null;
    }
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.offset);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed == _active) return;
    setState(() => _active = resumed);
    if (resumed) {
      _startScene();
    } else {
      _pauseScene();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    flow.isReducedMotion = MediaQuery.disableAnimationsOf(context);
    if (!_eggImagesPrepared) {
      _eggImagesPrepared = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_prepareEggImages());
      });
    }
  }

  Future<void> _prepareEggImages() async {
    try {
      await EggBreakScene.prepare();
      return;
    } catch (_) {
      // Keep the PNG fallback ready if the Rive file cannot load.
    }
    for (final egg in EggBreakScene.eggs) {
      if (!mounted) return;
      try {
        await precacheImage(
            ResizeImage(AssetImage(egg.$2), width: 240), context);
      } catch (_) {
        // A missing illustration must not interrupt onboarding.
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  Future<void> _advance() async {
    if (!mounted || !_active || _advancing || _navigated) return;
    _advancing = true;
    _sceneTimer = null;
    _timerStartedAt = null;
    await _fade.forward(from: 0);
    if (!mounted) return;
    if (widget.replay && flow.currentScene == 6) {
      _navigated = true;
      context.go('/main-menu');
      return;
    }
    if (flow.currentScene == names.length - 1) {
      final saved = flow.onboardingCompleted || await flow.finish();
      if (mounted && saved && !_navigated) {
        _navigated = true;
        context.go('/main-menu');
        return;
      }
    } else {
      final previous = flow.currentScene;
      await flow.moveTo(previous + 1);
      if (!mounted) return;
      flow.settle();
      if (flow.currentScene != previous && _scroll.hasClients) {
        _scroll.jumpTo(0);
      }
    }
    if (!mounted) return;
    await _fade.reverse();
    if (!mounted) return;
    _advancing = false;
    _remaining = _sceneDuration;
    _startScene();
  }

  Future<void> _saveChoice(Future<void> Function() save) async {
    if (_choiceBusy || _advancing) return;
    setState(() {
      _choiceBusy = true;
      _selectionError = null;
    });
    try {
      await save();
      if (mounted) await _advance();
    } catch (_) {
      if (mounted) {
        setState(() => _selectionError = 'Seçimin kaydedilemedi. Tekrar dene.');
      }
    } finally {
      if (mounted) setState(() => _choiceBusy = false);
    }
  }

  void _continueFromAge() => unawaited(_saveChoice(() async {
        await _profileStore.saveAge(_age);
        _interests.clear();
      }));

  void _continueFromInterests() {
    if (_interests.isEmpty) return;
    unawaited(_saveChoice(() => _profileStore.saveInterests(_interests)));
  }

  void _toggleInterest(String id) {
    if (_choiceBusy || _advancing) return;
    setState(() {
      if (!_interests.add(id)) _interests.remove(id);
    });
    _remaining = _sceneDuration;
    _startScene();
  }

  void _chooseGender(String gender) => unawaited(_saveChoice(() async {
        await _profileStore.saveGender(gender);
      }));

  Future<void> _connectDemoProfile() async {
    if (_choiceBusy || _advancing) return;
    if (_demoPlayerName != null) {
      await _advance();
      return;
    }
    setState(() {
      _choiceBusy = true;
      _selectionError = null;
    });
    try {
      final player = await _playGames.connect();
      if (!mounted) return;
      setState(() => _demoPlayerName = player.displayName);
    } catch (_) {
      if (mounted) {
        setState(
            () => _selectionError = 'Demo profili açılamadı. Tekrar dene.');
      }
    } finally {
      if (mounted) setState(() => _choiceBusy = false);
    }
  }

  @override
  void dispose() {
    _sceneTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    flow.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _scene() => switch (flow.currentScene) {
        0 => const WelcomeScene(),
        1 => const EggBreakScene(),
        2 => const PuzzleScene(),
        3 => const DiamondScene(),
        4 => const ProvinceScene(),
        5 => const ToyRewardScene(),
        6 => const AdventureStartScene(),
        7 => AgeSelectionScene(
            age: _age,
            onChanged: (age) => setState(() => _age = age),
            onChangeEnd: _continueFromAge),
        8 => ToyInterestScene(
            age: _age, selected: _interests, onToggle: _toggleInterest),
        9 => GenderSelectionScene(onSelect: _chooseGender),
        _ => PlayGamesScene(
            onConnect: () => unawaited(_connectDemoProfile()),
            onSkip: () => unawaited(_advance()),
            busy: _choiceBusy,
            playerName: _demoPlayerName,
            error: _selectionError),
      };

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
        child: TickerMode(
          enabled: _active,
          child: AnimatedBuilder(
            animation: flow,
            builder: (context, _) => Scaffold(
              backgroundColor: SplashColors.bgDeep,
              body: SplashBackground(
                child: Stack(fit: StackFit.expand, children: [
                  SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(24, 18, 24, 8),
                            child: Text('BEYZ-İ HÜMAYUN',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: SplashColors.goldLight,
                                    fontSize: 12,
                                    letterSpacing: 1.8,
                                    fontFamily: 'serif')),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                            child: OnboardingProgressOrnament(
                                scene: flow.currentScene,
                                total: widget.replay ? 7 : 11),
                          ),
                          Expanded(
                            child: flow.loading
                                ? const Center(
                                    child: Text('Sarayın kapıları açılıyor…',
                                        style: TextStyle(
                                            color: SplashColors.eggCream)))
                                : SingleChildScrollView(
                                    controller: _scroll,
                                    padding: const EdgeInsets.fromLTRB(
                                        24, 20, 24, 24),
                                    child: Column(children: [
                                      Text(
                                          names[flow.currentScene]
                                              .toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: SplashColors.textMuted,
                                              fontSize: 10,
                                              letterSpacing: 2)),
                                      const SizedBox(height: 12),
                                      Semantics(
                                          header: true,
                                          child: Text(
                                            titles[flow.currentScene],
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                color: SplashColors.goldLight,
                                                fontFamily: 'serif',
                                                fontWeight: FontWeight.bold,
                                                fontSize: 30,
                                                height: 1.18),
                                          )),
                                      const SizedBox(height: 16),
                                      Text(descriptions[flow.currentScene],
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: SplashColors.eggCream,
                                              fontSize: 14,
                                              height: 1.55)),
                                      const SizedBox(height: 20),
                                      _scene(),
                                    ]),
                                  ),
                          ),
                          if (flow.error != null)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Semantics(
                                  liveRegion: true,
                                  child: Text(flow.error!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: SplashColors.eggCream))),
                            ),
                          if (_selectionError != null &&
                              flow.currentScene != 10)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(_selectionError!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: SplashColors.eggCream)),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                            child: Text(
                                flow.currentScene < 7
                                    ? 'Bir sonraki sahne otomatik açılır'
                                    : 'Seçimini yaparak devam et',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: SplashColors.textMuted,
                                    fontSize: 11)),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _fade,
                      builder: (context, _) => ColoredBox(
                        color:
                            SplashColors.bgDeep.withValues(alpha: _fade.value),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
