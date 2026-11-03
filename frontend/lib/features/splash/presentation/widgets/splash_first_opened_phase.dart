import 'package:flutter/material.dart';
import '../controllers/splash_animation_controller.dart';
import 'splash_full_image.dart';
import 'splash_version_text.dart';

final class SplashFirstOpenedPhase extends StatelessWidget {
  const SplashFirstOpenedPhase({required this.animation, super.key});
  final SplashAnimationController animation;
  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: animation.second,
        child: AnimatedBuilder(
          animation: animation.second,
          child: const Stack(fit: StackFit.expand, children: [
            RepaintBoundary(child: SplashFullImage()),
            SafeArea(
                child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: SplashVersionText()))),
          ]),
          builder: (context, child) => Transform.scale(
            scale: animation.reducedMotion
                ? 1
                : 0.6 + animation.second.value * 0.4,
            child: child,
          ),
        ),
      );
}
