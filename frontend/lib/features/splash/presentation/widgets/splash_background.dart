import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/splash_colors.dart';

final class SplashBackground extends StatelessWidget {
  const SplashBackground({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(gradient: SplashColors.background),
        child: Stack(fit: StackFit.expand, children: [
          const IgnorePointer(
              child: RepaintBoundary(child: CustomPaint(painter: _Pattern()))),
          child,
        ]),
      );
}

final class _Pattern extends CustomPainter {
  const _Pattern();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SplashColors.gold.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 76.0;
    for (var y = -step; y < size.height + step; y += step) {
      for (var x = -step; x < size.width + step; x += step) {
        final path = Path();
        for (var i = 0; i < 16; i++) {
          final angle = i * math.pi / 8;
          final radius = i.isEven ? 32.0 : 14.0;
          final point = Offset(
              x + math.cos(angle) * radius, y + math.sin(angle) * radius);
          if (i == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Pattern oldDelegate) => false;
}
