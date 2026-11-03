import 'package:flutter/material.dart';
import '../../theme/splash_colors.dart';

final class GoldenButton extends StatelessWidget {
  const GoldenButton(
      {required this.label,
      required this.onPressed,
      this.icon = Icons.auto_awesome,
      this.busy = false,
      super.key});
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool busy;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: busy ? null : onPressed,
        icon: Icon(busy ? Icons.hourglass_top_rounded : icon, size: 20),
        label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(busy ? 'Kaydediliyor…' : label,
                textAlign: TextAlign.center)),
        style: FilledButton.styleFrom(
          backgroundColor: SplashColors.goldLight,
          foregroundColor: SplashColors.bgDeep,
          disabledBackgroundColor: SplashColors.gold.withValues(alpha: 0.18),
          disabledForegroundColor: SplashColors.eggCream.withValues(alpha: 0.5),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          side: const BorderSide(color: SplashColors.gold),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          minimumSize: const Size.fromHeight(56),
        ),
      );
}
