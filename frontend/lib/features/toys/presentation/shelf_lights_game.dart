import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// A single lightweight Flame layer illuminates the cabinet behind the UI.
final class ShelfLightsGame extends FlameGame {
  double _elapsed = 0;

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (var row = 0; row < 2; row++) {
      for (var column = 0; column < 4; column++) {
        final x = size.x * (column + .5) / 4;
        final y = size.y * (row == 0 ? .10 : .56);
        final glow = .12 + .035 * math.sin(_elapsed * 1.4 + column + row);
        final center = Offset(x, y);
        final radius = size.x * .13;
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(colors: [
              Color.fromRGBO(255, 193, 73, glow),
              const Color(0x00FFB52E),
            ]).createShader(Rect.fromCircle(center: center, radius: radius)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: center, width: 13, height: 3),
          Paint()..color = const Color(0xBFFFF0B0),
        );
      }
    }
  }
}
