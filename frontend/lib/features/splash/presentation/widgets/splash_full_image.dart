import 'package:flutter/material.dart';
import '../../../../core/constants/splash_durations.dart';
import '../../../../core/theme/splash_colors.dart';
import 'splash_logo.dart';

/// Portrait artwork composed from the supplied transparent app.png.
final class SplashFullImage extends StatelessWidget {
  const SplashFullImage({super.key});
  @override
  Widget build(BuildContext context) => ClipRect(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.center,
            child: SizedBox(
              width: SplashDimensions.artWidth,
              height: SplashDimensions.artHeight,
              child: DecoratedBox(
                decoration:
                    const BoxDecoration(gradient: SplashColors.background),
                child: Stack(fit: StackFit.expand, children: [
                  const DecoratedBox(
                      decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.12),
                      radius: 0.8,
                      colors: [Color(0x557A481B), Color(0x004A0D14)],
                    ),
                  )),
                  Positioned.fill(
                    left: 65,
                    right: 65,
                    top: 120,
                    bottom: 120,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      border: Border.all(
                          color: SplashColors.gold.withValues(alpha: 0.4),
                          width: 2),
                      borderRadius: BorderRadius.circular(360),
                    )),
                  ),
                  Positioned.fill(
                    left: 84,
                    right: 84,
                    top: 140,
                    bottom: 140,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      border: Border.all(
                          color: SplashColors.gold.withValues(alpha: 0.18),
                          width: 1),
                      borderRadius: BorderRadius.circular(350),
                    )),
                  ),
                  const Align(
                    alignment: Alignment(0, -0.1),
                    child: SizedBox(width: 820, child: SplashLogo()),
                  ),
                  const Positioned(
                    left: 160,
                    right: 160,
                    bottom: 350,
                    child: Column(children: [
                      Text('✦',
                          style: TextStyle(
                              color: SplashColors.gold, fontSize: 38)),
                      SizedBox(height: 30),
                      Text('HER YUMURTADA BİR HAZİNE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: SplashColors.eggCream,
                              fontFamily: 'serif',
                              fontSize: 27,
                              letterSpacing: 5)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
