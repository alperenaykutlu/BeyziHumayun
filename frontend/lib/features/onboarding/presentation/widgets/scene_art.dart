import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

/// Independent vector layers: the egg, palace and treasure stay sharp on tablets.
final class RoyalEgg extends StatelessWidget {
  const RoyalEgg({this.cracks = 0, this.size = 180, super.key});
  final int cracks;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size * 1.2,
      child: CustomPaint(painter: _EggPainter(cracks)));
}

final class _EggPainter extends CustomPainter {
  const _EggPainter(this.cracks);
  final int cracks;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 180, size.height / 216);
    final shell = Path()
      ..moveTo(90, 5)
      ..cubicTo(55, 5, 14, 81, 14, 137)
      ..cubicTo(14, 227, 166, 227, 166, 137)
      ..cubicTo(166, 81, 125, 5, 90, 5)
      ..close();
    canvas.drawOval(const Rect.fromLTWH(20, 190, 140, 20),
        Paint()..color = Colors.black.withValues(alpha: 0.25));
    canvas.drawPath(
        shell,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFAE5),
              SplashColors.eggCream,
              Color(0xFFB8873D)
            ],
          ).createShader(const Rect.fromLTWH(14, 5, 152, 200)));
    canvas.drawPath(
        shell,
        Paint()
          ..color = SplashColors.gold
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke);
    final line = Paint()
      ..color = SplashColors.gold
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
        const Rect.fromLTWH(30, 74, 120, 100), 0.2, math.pi - 0.4, false, line);
    canvas.drawArc(
        const Rect.fromLTWH(50, 95, 80, 80), 0, math.pi, false, line);
    for (var i = 0; i < 5; i++) {
      final x = 50.0 + i * 20;
      canvas.drawCircle(Offset(x, 155 + math.sin(i * math.pi / 4) * 15), 3,
          Paint()..color = SplashColors.gold);
    }
    canvas.drawOval(const Rect.fromLTWH(42, 44, 16, 48),
        Paint()..color = Colors.white.withValues(alpha: 0.5));
    if (cracks > 0) {
      final path = Path()
        ..moveTo(96, 32)
        ..lineTo(77, 63)
        ..lineTo(98, 81)
        ..lineTo(73, 110)
        ..lineTo(94, 130);
      if (cracks > 1) {
        path
          ..lineTo(68, 155)
          ..lineTo(87, 184);
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = SplashColors.bgDeep
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
      if (cracks > 2) {
        canvas.drawPath(
            Path()
              ..moveTo(98, 81)
              ..lineTo(130, 91)
              ..lineTo(150, 120),
            Paint()
              ..color = SplashColors.goldLight
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EggPainter oldDelegate) =>
      oldDelegate.cracks != cracks;
}

final class Palace extends StatelessWidget {
  const Palace({super.key});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _PalacePainter(), size: const Size(360, 300));
}

final class _PalacePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 360, size.height / 300);
    final gold = Paint()..color = SplashColors.gold;
    final blue = Paint()
      ..shader = const LinearGradient(colors: [
        Color(0xFF163559),
        Color(0xFF3486BE),
        Color(0xFF163559),
      ]).createShader(const Rect.fromLTWH(90, 25, 180, 100));
    c.drawRect(const Rect.fromLTWH(70, 125, 220, 175),
        Paint()..color = const Color(0xFF99532F));
    c.drawArc(
        const Rect.fromLTWH(90, 25, 180, 200), math.pi, math.pi, true, blue);
    c.drawRect(const Rect.fromLTWH(85, 120, 190, 9), gold);
    c.drawRect(const Rect.fromLTWH(177, 5, 6, 28), gold);
    c.drawCircle(const Offset(180, 7), 7, gold);
    for (final x in [30.0, 310.0]) {
      c.drawRect(Rect.fromLTWH(x - 12, 85, 24, 215),
          Paint()..color = const Color(0xFFCBA468));
      c.drawPath(
          Path()
            ..moveTo(x - 18, 85)
            ..lineTo(x, 20)
            ..lineTo(x + 18, 85)
            ..close(),
          blue);
      c.drawRect(Rect.fromLTWH(x - 17, 113, 34, 8), gold);
    }
    final gate = Path()
      ..moveTo(140, 300)
      ..lineTo(140, 205)
      ..quadraticBezierTo(140, 160, 180, 145)
      ..quadraticBezierTo(220, 160, 220, 205)
      ..lineTo(220, 300)
      ..close();
    c.drawPath(gate, Paint()..color = SplashColors.bgDeep);
    c.drawPath(
        gate,
        Paint()
          ..color = SplashColors.gold
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke);
    for (final x in [95.0, 245.0]) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, 160, 20, 45), const Radius.circular(10)),
          blue);
    }
  }

  @override
  bool shouldRepaint(covariant _PalacePainter oldDelegate) => false;
}

final class TreasureChest extends StatelessWidget {
  const TreasureChest({required this.open, super.key});
  final bool open;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 210,
        height: 160,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Container(
              width: 210,
              height: 110,
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFB86F28), Color(0xFF522718)]),
                  border: Border.all(color: SplashColors.gold, width: 4),
                  borderRadius: BorderRadius.circular(18))),
          AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              left: 0,
              right: 0,
              bottom: open ? 115 : 85,
              child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                      color: SplashColors.burgundy,
                      border: Border.all(color: SplashColors.gold, width: 4),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(35))))),
          const Positioned(
              bottom: 35,
              child: Icon(Icons.lock_rounded,
                  color: SplashColors.goldLight, size: 35)),
        ]),
      );
}
