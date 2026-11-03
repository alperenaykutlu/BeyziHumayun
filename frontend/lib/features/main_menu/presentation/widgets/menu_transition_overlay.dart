import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';
import 'menu_objects.dart';

enum MenuTransitionKind {
  play,
  toys,
  collection,
  statistics,
  settings,
  profile
}

final class MenuTransitionOverlay extends StatelessWidget {
  const MenuTransitionOverlay({
    required this.animation,
    required this.source,
    required this.asset,
    required this.kind,
    super.key,
  });
  final Animation<double> animation;
  final Rect source;
  final String asset;
  final MenuTransitionKind kind;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final t = Curves.easeInOutCubic.transform(animation.value);
              final size = MediaQuery.sizeOf(context);
              final target = Rect.fromCenter(
                center: Offset(size.width / 2, size.height / 2),
                width: size.width * 1.55,
                height: size.height * 1.55,
              );
              final rect = Rect.lerp(source, target, t)!;
              return Stack(children: [
                Positioned.fill(
                    child: ColoredBox(
                  color: SplashColors.bgDeep
                      .withValues(alpha: (t * 1.25).clamp(0, 1)),
                )),
                Positioned.fromRect(
                    rect: rect,
                    child: Opacity(
                      opacity: (1 - (t - .72).clamp(0, .28) / .28).clamp(0, 1),
                      child: Transform.rotate(
                        angle:
                            kind == MenuTransitionKind.settings ? t * .18 : 0,
                        child: kind == MenuTransitionKind.play
                            ? const CentralEggArtwork(startWithCelebrate: true)
                            : MenuIllustration(asset: asset),
                      ),
                    )),
                if (kind == MenuTransitionKind.toys && t > .1)
                  _ToySpill(source: source, progress: t),
                if (kind == MenuTransitionKind.settings && t > .1)
                  _GearBurst(source: source, progress: t),
                if (kind == MenuTransitionKind.collection && t > .15)
                  Positioned.fill(
                      child: Opacity(
                    opacity: (t * .45).clamp(0, .45),
                    child: Transform.translate(
                      offset: Offset(size.width * (1 - t), 0),
                      child: const ColoredBox(color: SplashColors.parchment),
                    ),
                  )),
              ]);
            }),
      );
}

final class _ToySpill extends StatelessWidget {
  const _ToySpill({required this.source, required this.progress});
  final Rect source;
  final double progress;
  @override
  Widget build(BuildContext context) {
    final spill = ((progress - .12) / .88).clamp(0.0, 1.0);
    return Stack(children: [
      Positioned(
        left: source.left + source.width * .1,
        top: source.top + source.height * (.12 - .3 * spill),
        width: source.width * 1.05,
        child: Transform.rotate(
          angle: -.55 * spill,
          alignment: Alignment.bottomLeft,
          child: Container(
              height: 16 + 10 * spill,
              decoration: BoxDecoration(
                  color: SplashColors.burgundy,
                  border: Border.all(color: SplashColors.goldLight, width: 3),
                  borderRadius: BorderRadius.circular(15))),
        ),
      ),
      for (final toy in [
        ('🧸', -1.0, -.28),
        ('🤖', 0.0, -.43),
        ('🚗', 1.0, -.23),
      ])
        Positioned(
          left: source.center.dx +
              toy.$2 * (source.width * .55 + spill * 55) -
              21,
          top: source.top +
              source.height * .35 +
              spill * toy.$3 * source.height +
              math.sin(spill * math.pi) * -35,
          child: Transform.rotate(
            angle: toy.$2 * spill * .6,
            child: Text(toy.$1, style: TextStyle(fontSize: 27 + spill * 11)),
          ),
        ),
    ]);
  }
}

final class _GearBurst extends StatelessWidget {
  const _GearBurst({required this.source, required this.progress});
  final Rect source;
  final double progress;
  @override
  Widget build(BuildContext context) => Stack(children: [
        for (final gear in [(0.0, -1.0, 54.0), (1.0, 1.0, 36.0)])
          Positioned(
            left: source.center.dx - 35 + gear.$1 * 38,
            top: source.center.dy - 55 - gear.$1 * 22,
            child: Transform.rotate(
              angle: progress * math.pi * 2 * gear.$2,
              child: Icon(Icons.settings,
                  color: SplashColors.goldLight, size: gear.$3 + progress * 22),
            ),
          ),
      ]);
}
