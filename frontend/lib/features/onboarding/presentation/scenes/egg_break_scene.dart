import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_panel.dart';

final class EggBreakScene extends StatelessWidget {
  const EggBreakScene({super.key});
  static const eggs = [
    ('Ornitorenk', 'eggs/ornitorenk.png'),
    ('Dragon', 'eggs/dragon.png'),
    ('Pterozor', 'eggs/prex.png'),
    ('T-Rex', 'eggs/trex.png'),
    ('Elephant Bird Egg', 'eggs/elephantbird.png'),
    ('Anka', 'eggs/anka.png'),
    ('Ebabil', 'eggs/ebabil.png'),
  ];
  static const tiers = ['Bronz', 'Gümüş', 'Altın', 'Elmas', 'Nadir', 'Yekta'];
  static final rive.FileLoader _fileLoader = rive.FileLoader.fromAsset(
    'rive/eggs/build/onboarding_eggs.riv',
    riveFactory: rive.Factory.flutter,
  );

  static Future<void> prepare() async {
    await _fileLoader.file();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('DEĞERİ ARTAN 7 YUMURTA',
            style: TextStyle(
                color: SplashColors.gold, fontSize: 11, letterSpacing: 2)),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth < 350 ? 2 : 3;
          final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 20,
              children: List.generate(
                  eggs.length,
                  (i) => SizedBox(
                        width: width,
                        child: Column(children: [
                          SizedBox(
                              width: 100,
                              height: 112,
                              child: rive.RiveWidgetBuilder(
                                fileLoader: _fileLoader,
                                artboardSelector: rive.ArtboardSelector.byName(
                                    eggs[i]
                                        .$2
                                        .split('/')
                                        .last
                                        .split('.')
                                        .first),
                                builder: (context, state) => switch (state) {
                                  rive.RiveLoaded() => rive.RiveWidget(
                                      controller: state.controller,
                                      fit: rive.Fit.contain),
                                  _ => Image.asset(eggs[i].$2,
                                      fit: BoxFit.contain,
                                      cacheWidth: 240,
                                      filterQuality: FilterQuality.medium),
                                },
                              )),
                          const SizedBox(height: 8),
                          Text('${i + 1}. ${eggs[i].$1}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: SplashColors.eggCream,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ]),
                      )));
        }),
        const SizedBox(height: 24),
        const ScenePanel(
            child: Column(children: [
          Text('6 zorluk kademesi',
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontFamily: 'serif',
                  fontSize: 22)),
          SizedBox(height: 12),
          Text('Bronz → Gümüş → Altın → Elmas → Nadir → Yekta',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.eggCream, height: 1.8)),
          SizedBox(height: 14),
          Text(
              'Her yumurta, türüne ve zorluğuna göre belirlenen sayıda dokunuşla kırılır. İçinden yeni bir soru çıkar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.textMuted)),
          SizedBox(height: 12),
          Text('Bildikçe sorular zorlaşır, yumurtalar daha da değerlenir.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: SplashColors.goldLight, fontWeight: FontWeight.bold)),
        ])),
      ]);
}
