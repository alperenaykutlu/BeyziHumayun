import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/splash_colors.dart';
import '../controllers/splash_animation_controller.dart';
import '../widgets/splash_background.dart';
import '../widgets/splash_dim_overlay.dart';
import '../widgets/splash_first_opened_phase.dart';
import '../widgets/splash_intro_phase.dart';
import '../widgets/splash_title.dart';

/// Frontend-only opening sequence. Startup services are intentionally deferred.
final class SplashPage extends StatefulWidget {
  const SplashPage({this.onFinished, super.key});

  final VoidCallback? onFinished;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

final class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final SplashAnimationController _animation =
      SplashAnimationController(vsync: this);
  bool _precacheStarted = false;
  bool _ready = false;
  bool _assetFailed = false;
  bool _notified = false;

  void _finish() {
    if (_notified || !mounted) return;
    _notified = true;
    widget.onFinished?.call();
  }

  @override
  void initState() {
    super.initState();
    _animation.timeline.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_precacheStarted) {
      _precacheStarted = true;
      _animation.configure(reduced);
      _prepareImage();
    } else if (_animation.reducedMotion != reduced) {
      _animation.configure(reduced);
    }
  }

  Future<void> _prepareImage() async {
    // Both phases share this image, so one decode prepares the entire sequence.
    var failed = false;
    await precacheImage(const AssetImage(AssetPaths.splashEmblem), context,
        onError: (error, stack) {
      failed = true;
      debugPrint('Splash image could not be loaded: $error');
    });
    if (!mounted) return;
    setState(() {
      _ready = true;
      _assetFailed = failed;
    });
    if (!failed) {
      _animation.timeline.forward();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: SplashColors.bgDeep,
          body: !_ready
              ? const SizedBox.expand()
              : _assetFailed
                  ? const Center(
                      child: Padding(
                          padding: EdgeInsets.all(24), child: SplashTitle()))
                  : SplashBackground(
                      child: Stack(fit: StackFit.expand, children: [
                        SplashDimOverlay(animation: _animation.dim),
                        SplashIntroPhase(animation: _animation),
                        SplashFirstOpenedPhase(animation: _animation),
                      ]),
                    ),
        ),
      );
}
