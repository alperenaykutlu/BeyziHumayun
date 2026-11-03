import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_panel.dart';

final class PuzzleScene extends StatelessWidget {
  const PuzzleScene({super.key});
  static const entries = <(IconData, String, String)>[
    (Icons.calculate_outlined, 'Matematiksel işlemler', 'Sayılar ve işlemlerle zihnini çalıştır.'),
    (Icons.abc, 'Bilgi soruları', 'Doğru cevabın harfleriyle bütün kutuları doldur.'),
    (Icons.grid_view_rounded, 'Wordle', 'Harf ve konum ipuçlarından kelimeyi keşfet.'),
    (Icons.shuffle_rounded, 'Karışık harfler', 'Harfleri düzenle, kelimeyi tamamla.'),
    (Icons.quiz_outlined, 'Şıklı sorular', 'Seçenekler arasından doğru cevabı bul.'),
  ];
  @override
  Widget build(BuildContext context) => Column(children: [
    const ScenePanel(light: true, child: Column(children: [
      Icon(Icons.auto_awesome, color: SplashColors.gold, size: 34),
      SizedBox(height: 10),
      Text('Bir yumurta kırılır.\nYeni bir soru açılır.',
        textAlign: TextAlign.center, style: TextStyle(fontFamily: 'serif', fontSize: 25)),
      SizedBox(height: 8),
      Text('Her doğru cevap, daha zorlu bir keşfin başlangıcı.',
        textAlign: TextAlign.center),
    ])),
    const SizedBox(height: 24),
    for (final entry in entries)
      Padding(padding: const EdgeInsets.only(bottom: 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
            color: SplashColors.gold.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Icon(entry.$1, color: SplashColors.goldLight, size: 25)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.$2, style: const TextStyle(color: SplashColors.eggCream, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(entry.$3, style: const TextStyle(color: SplashColors.textMuted, height: 1.5)),
          ])),
        ])),
  ]);
}
