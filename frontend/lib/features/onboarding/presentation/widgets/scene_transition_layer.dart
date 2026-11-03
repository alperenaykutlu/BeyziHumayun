import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import '../animations/onboarding_motion_tokens.dart';

/// One animation drives the foreground, parallax and short-lived light flecks.
final class SceneTransitionLayer extends StatefulWidget {
  const SceneTransitionLayer(
      {required this.child, required this.onFinished, super.key});
  final Widget child;
  final VoidCallback onFinished;
  @override
  State<SceneTransitionLayer> createState() => _SceneTransitionLayerState();
}

final class _SceneTransitionLayerState extends State<SceneTransitionLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: OnboardingMotion.transition);
  bool _started = false;
  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onFinished();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    } else if (MediaQuery.disableAnimationsOf(context) &&
        _controller.isAnimating) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          return Stack(children: [
            Opacity(
                opacity: t,
                child: Transform.translate(
                    offset: Offset(0, 18 * (1 - t)), child: child)),
            if (!MediaQuery.disableAnimationsOf(context))
              Positioned.fill(
                  child: IgnorePointer(
                      child: CustomPaint(
                          painter: _LightPainter(_controller.value)))),
          ]);
        },
      );
}

final class _LightPainter extends CustomPainter {
  const _LightPainter(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint()
      ..color = SplashColors.goldLight
          .withValues(alpha: math.sin(progress * math.pi) * 0.5);
    for (var i = 0; i < 14; i++) {
      final x = size.width * ((i * 0.618) % 1);
      final y = size.height * ((i * 0.37) % 1) - progress * 35;
      canvas.drawCircle(Offset(x, y), i.isEven ? 2 : 1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
