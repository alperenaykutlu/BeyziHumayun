import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_art.dart';
import '../widgets/scene_panel.dart';

final class DiamondScene extends StatelessWidget {
  const DiamondScene({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.diamond_rounded, color: Color(0xFF5CC8F0), size: 48),
          SizedBox(width: 14),
          Text('25',
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontSize: 52,
                  fontWeight: FontWeight.bold)),
        ]),
        const Text('BAŞLANGIÇ ELMASI',
            style: TextStyle(
                color: SplashColors.textMuted, fontSize: 11, letterSpacing: 2)),
        const SizedBox(height: 22),
        const TreasureChest(open: true),
        const SizedBox(height: 24),
        const ScenePanel(
            child: Column(children: [
          Text('9. soruda özel dönüş hakkı',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontSize: 22,
                  fontFamily: 'serif')),
          SizedBox(height: 16),
          _Rule(Icons.diamond_outlined, '3 elmasla geri dön',
              'Yalnızca 9. soruda, kaldığın aynı soruya geri dönebilirsin.'),
        ])),
        const SizedBox(height: 18),
        const Text(
            'Bu ekranda elmas harcanmaz; yalnızca oyun kuralı tanıtılır.',
            textAlign: TextAlign.center,
            style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      ]);
}

final class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: const Color(0xFF5CC8F0), size: 25),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: SplashColors.eggCream, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(description,
              style:
                  const TextStyle(color: SplashColors.textMuted, height: 1.5)),
        ])),
      ]);
}
