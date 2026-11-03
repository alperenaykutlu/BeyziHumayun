import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_art.dart';
import '../widgets/scene_panel.dart';

final class WelcomeScene extends StatelessWidget {
  const WelcomeScene({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
    SizedBox(height: 260, child: Stack(alignment: Alignment.center, children: [
      const Positioned.fill(child: Opacity(opacity: 0.55, child: Palace())),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 1000),
        builder: (context, value, child) => Transform.translate(
          offset: Offset(0, 30 * (1 - value)), child: Opacity(opacity: value, child: child)),
        child: const Padding(padding: EdgeInsets.only(top: 35), child: RoyalEgg(size: 145)),
      ),
    ])),
    const SizedBox(height: 20),
    const ScenePanel(child: Column(children: [
      Text('Sana uygun bir macera', style: TextStyle(color: SplashColors.goldLight, fontSize: 21, fontFamily: 'serif')),
      SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 10, children: [
        _AgeGroup('7–12'), _AgeGroup('12–16'), _AgeGroup('16+'),
      ]),
      SizedBox(height: 16),
      Text('Her yaş kategorisinde kolay, orta ve zor seviyeler.',
        textAlign: TextAlign.center, style: TextStyle(color: SplashColors.eggCream)),
      SizedBox(height: 10),
      Text('Bulmaca çöz, oyun oyna; elmaslarını ve koleksiyonunu biriktir.',
        textAlign: TextAlign.center, style: TextStyle(color: SplashColors.textMuted)),
    ])),
  ]);
}
final class _AgeGroup extends StatelessWidget {
  const _AgeGroup(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
      border: Border.all(color: SplashColors.gold.withValues(alpha: 0.6))),
    child: Text(label, style: const TextStyle(color: SplashColors.goldLight, fontWeight: FontWeight.bold)));
}
