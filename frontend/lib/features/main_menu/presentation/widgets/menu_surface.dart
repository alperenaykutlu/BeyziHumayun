import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

final class MenuSurface extends StatelessWidget {
  const MenuSurface({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF87283A), Color(0xFF4A0D14)]),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: SplashColors.gold.withValues(alpha: 0.3)),
      ),
      child: child);
}

final class MenuEmpty extends StatelessWidget {
  const MenuEmpty(
      {required this.message,
      this.icon = Icons.auto_awesome_outlined,
      super.key});
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Icon(icon, color: SplashColors.gold, size: 32),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: SplashColors.eggCream, height: 1.5)),
        ]),
      );
}
