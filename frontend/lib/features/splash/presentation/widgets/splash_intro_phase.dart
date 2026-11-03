import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/splash_durations.dart';
import '../../../../core/theme/splash_colors.dart';
import '../controllers/splash_animation_controller.dart';
import 'splash_logo.dart';
import 'splash_title.dart';
import 'splash_wipe_mask.dart';

final class SplashIntroPhase extends StatelessWidget {
  const SplashIntroPhase({required this.animation, super.key});
  final SplashAnimationController animation;
  @override
  Widget build(BuildContext context) => SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final width = math.min(
              constraints.maxWidth * SplashDimensions.logoWidthFraction,
              SplashDimensions.logoMaxWidth);
          final group = RepaintBoundary(
            child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: animation.timeline,
                      child: const AspectRatio(
                          aspectRatio: 466 / 522, child: SplashLogo()),
                      builder: (context, child) {
                        final pulse =
                            math.sin(animation.settle.value * math.pi);
                        return Opacity(
                          opacity: animation.reveal.value,
                          child: Transform.scale(
                            scale: animation.reducedMotion
                                ? 1
                                : animation.reveal.value * (1 + pulse * 0.04),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: animation.reducedMotion
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: SplashColors.goldLight
                                              .withValues(alpha: pulse * 0.35),
                                          blurRadius: 40,
                                          spreadRadius: 4,
                                        )
                                      ],
                              ),
                              child: child,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    FadeTransition(
                      opacity: animation.title,
                      child: AnimatedBuilder(
                        animation: animation.title,
                        child: const SplashTitle(),
                        builder: (context, child) => Transform.translate(
                          offset: Offset(
                              0,
                              animation.reducedMotion
                                  ? 0
                                  : SplashDimensions.titleOffset *
                                      (1 - animation.title.value)),
                          child: child,
                        ),
                      ),
                    ),
                  ],
                )),
          );
          return Align(
            alignment: const Alignment(0, -0.1),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: animation.reducedMotion
                    ? FadeTransition(
                        opacity: ReverseAnimation(animation.introFade),
                        child: group)
                    : SplashWipeMask(progress: animation.wipe, child: group),
              ),
            ),
          );
        }),
      );
}
