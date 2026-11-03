import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/splash_colors.dart';

final class SplashVersionText extends StatelessWidget {
  const SplashVersionText({super.key});

  @override
  Widget build(BuildContext context) => const Text(
        AppConstants.versionLabel,
        style: TextStyle(
          color: SplashColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      );
}
