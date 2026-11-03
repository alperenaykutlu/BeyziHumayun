import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

final class ScenePanel extends StatelessWidget {
  const ScenePanel({required this.child, this.light = false, super.key});
  final Widget child;
  final bool light;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: light
              ? const Color(0xFFF3E3BD)
              : SplashColors.bgDeep.withValues(alpha: 0.65),
          border: Border.all(color: SplashColors.gold.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(light ? 12 : 24),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8))
          ],
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(
              color: light ? SplashColors.bgDeep : SplashColors.eggCream,
              height: 1.5),
          child: child,
        ),
      );
}
