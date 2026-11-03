import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import 'splash_title.dart';

final class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});
  @override
  Widget build(BuildContext context) => Image.asset(
        AssetPaths.splashEmblem,
        fit: BoxFit.contain,
        semanticLabel: 'Beyz-i Hümayun oyun logosu',
        errorBuilder: (context, error, stack) => const SplashTitle(),
      );
}
