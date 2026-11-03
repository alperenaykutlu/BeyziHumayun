import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'splash_style.dart';

final class SplashLoader extends StatefulWidget {
  const SplashLoader({super.key});

  @override
  State<SplashLoader> createState() => _SplashLoaderState();
}

final class _SplashLoaderState extends State<SplashLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashStyle.loadingCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.6;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Yükleniyor',
        child: RepaintBoundary(
          child: SizedBox(
            width: 144,
            height: 48,
            child: CustomPaint(
              painter: _EggLoaderPainter(_controller),
            ),
          ),
        ),
      );
}

final class _EggLoaderPainter extends CustomPainter {
  _EggLoaderPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    for (var index = 0; index < 3; index++) {
      final phase = (animation.value - index * 0.16) % 1;
      final fill = (math.sin(phase * math.pi * 2 - math.pi / 2) + 1) / 2;
      canvas.save();
      canvas.translate(size.width / 2 + (index - 1) * 38, size.height / 2);
      final shell = Path()
        ..moveTo(0, -16)
        ..cubicTo(9, -16, 16, 2, 12, 10)
        ..cubicTo(8, 20, -8, 20, -12, 10)
        ..cubicTo(-16, 2, -9, -16, 0, -16)
        ..close();
      canvas.drawPath(
          shell, Paint()..color = Colors.white.withValues(alpha: 0.7));
      canvas.save();
      canvas.clipPath(shell);
      canvas.drawRect(
        Rect.fromLTRB(-16, 18 - fill * 36, 16, 18),
        Paint()..color = SplashStyle.accent.withValues(alpha: 0.8),
      );
      canvas.restore();
      canvas.drawPath(
        shell,
        Paint()
          ..color = SplashStyle.accent.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      final crack = Path()
        ..moveTo(-4, -7)
        ..lineTo(2, -2)
        ..lineTo(-2, 3)
        ..lineTo(4, 7);
      canvas.drawPath(
        crack,
        Paint()
          ..color = Colors.white.withValues(alpha: fill)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _EggLoaderPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
