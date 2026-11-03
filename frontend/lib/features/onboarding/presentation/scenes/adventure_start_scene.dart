import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/splash_colors.dart';

final class AdventureStartScene extends StatelessWidget {
  const AdventureStartScene({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        SizedBox(
            height: 280,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: SplashColors.gold.withValues(alpha: 0.6)),
                      gradient: RadialGradient(colors: [
                        SplashColors.gold.withValues(alpha: 0.15),
                        Colors.transparent
                      ]))),
              Padding(
                  padding: const EdgeInsets.all(24),
                  child: Image.asset(AssetPaths.splashEmblem,
                      fit: BoxFit.contain,
                      semanticLabel: 'Beyz-i Hümayun amblemi')),
              for (final item in <(Alignment, IconData)>[
                (Alignment.topLeft, Icons.egg_outlined),
                (Alignment.topRight, Icons.article_outlined),
                (Alignment.bottomLeft, Icons.diamond_outlined),
                (Alignment.bottomRight, Icons.smart_toy_outlined),
              ])
                Align(
                    alignment: item.$1,
                    child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: SplashColors.bgDeep,
                            shape: BoxShape.circle,
                            border: Border.all(color: SplashColors.gold)),
                        child: Icon(item.$2,
                            color: SplashColors.goldLight, size: 24))),
            ])),
        const SizedBox(height: 16),
        const Text('1000. yumurtada büyük ödülü kap!',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: SplashColors.eggCream,
                fontSize: 18,
                fontFamily: 'serif')),
      ]);
}
