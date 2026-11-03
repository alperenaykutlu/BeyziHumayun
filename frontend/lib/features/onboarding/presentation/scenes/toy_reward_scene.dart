import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_panel.dart';

final class ToyRewardScene extends StatelessWidget {
  const ToyRewardScene({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        const Icon(Icons.card_giftcard_rounded,
            color: SplashColors.goldLight, size: 80),
        const SizedBox(height: 24),
        const ScenePanel(
            child: Column(children: [
          Text('100 yumurtalık yolculukta\noyuncağını seç!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontFamily: 'serif',
                  fontSize: 27)),
          SizedBox(height: 14),
          Text(
              'Bulmacaları çözerek 100 yumurtalık yolculuğu tamamla. Oyuncak seçme hakkı kazandığında istediğin oyuncağı seç.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.eggCream, height: 1.6)),
        ])),
        const SizedBox(height: 24),
        Row(children: [
          for (final icon in [
            Icons.train_rounded,
            Icons.smart_toy_rounded,
            Icons.rocket_launch_rounded
          ])
            Expanded(
                child: Container(
                    height: 130,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.18),
                              Colors.white.withValues(alpha: 0.02)
                            ]),
                        border: Border.all(
                            color: SplashColors.gold.withValues(alpha: 0.5)),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(60),
                            bottom: Radius.circular(16))),
                    child:
                        Icon(icon, color: const Color(0xFF5CC8F0), size: 42))),
        ]),
        const SizedBox(height: 18),
        const Text(
            'Görseller tanıtım amaçlıdır. Ödül hakkı, oyuncak seçenekleri ve teslimat koşulları ilgili ekranda doğrulanır.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: SplashColors.textMuted, fontSize: 12, height: 1.5)),
      ]);
}
