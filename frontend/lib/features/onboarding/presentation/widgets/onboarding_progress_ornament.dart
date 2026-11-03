import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

final class OnboardingProgressOrnament extends StatelessWidget {
  const OnboardingProgressOrnament(
      {required this.scene, this.total = 11, super.key});
  final int scene;
  final int total;
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Tanıtım, ${scene + 1} / $total',
        child: ExcludeSemantics(
            child: Row(children: [
          const Icon(Icons.auto_awesome, size: 14, color: SplashColors.gold),
          const SizedBox(width: 8),
          for (var i = 0; i < total; i++)
            Expanded(
                child: Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i <= scene
                          ? SplashColors.goldLight
                          : SplashColors.gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                          color: SplashColors.gold.withValues(alpha: 0.4)),
                    ))),
          const SizedBox(width: 8),
          Text('${scene + 1} / $total',
              style:
                  const TextStyle(color: SplashColors.textMuted, fontSize: 11)),
        ])),
      );
}
