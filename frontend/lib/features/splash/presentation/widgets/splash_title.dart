import 'package:flutter/material.dart';
import '../../../../core/constants/splash_durations.dart';
import '../../../../core/theme/splash_colors.dart';

final class SplashTitle extends StatelessWidget {
  const SplashTitle({super.key});
  @override
  Widget build(BuildContext context) => const Text(
        'Beyz-i Hümayun',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: SplashDimensions.titleSize,
          fontWeight: FontWeight.w600,
          color: SplashColors.goldLight,
          shadows: [
            Shadow(
                color: SplashColors.bgDeep, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
      );
}
