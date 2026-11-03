import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

final class SplashDimOverlay extends StatelessWidget {
  const SplashDimOverlay({required this.animation, super.key});
  final Animation<double> animation;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: FadeTransition(
          opacity: animation,
          child: ColoredBox(color: SplashColors.bgDeep.withValues(alpha: 0.35)),
        ),
      );
}
