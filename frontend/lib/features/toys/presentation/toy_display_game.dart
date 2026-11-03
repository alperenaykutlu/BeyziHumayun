import 'package:flame/game.dart';
import 'package:flame_rive/flame_rive.dart';
import 'package:flutter/painting.dart';
import 'package:rive/rive.dart' as rive;

/// One Flame game renders all ten independently animated Rive displays.
final class ToyDisplayGame extends FlameGame {
  ToyDisplayGame(
      {this.asset = 'rive/toys/build/toy_display.riv', this.artboards});
  final String asset;
  final List<String>? artboards;
  rive.File? _file;
  final _displays = <_Display>[];

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _file = await rive.File.asset(asset, riveFactory: rive.Factory.flutter);
    if (_file == null) return;
    for (var i = 0; i < 10; i++) {
      final artboard = await loadArtboard(_file!, artboardName: artboards?[i]);
      final display = _Display(artboard: artboard)
        ..position = Vector2((i % 5) * 118 + 3, (i ~/ 5) * 143 - 3)
        ..size = Vector2(100, 110);
      _displays.add(display);
      await add(display);
    }
  }

  @override
  void onDispose() {
    for (final display in _displays) {
      display.release();
    }
    _file?.dispose();
    super.onDispose();
  }
}

final class _Display extends RiveComponent {
  _Display({required super.artboard}) {
    _animation = artboard.animationNamed('idle');
  }

  rive.Animation? _animation;

  @override
  void update(double dt) {
    _animation?.advanceAndApply(dt);
    super.update(dt);
  }

  void release() {
    _animation?.dispose();
    artboard.dispose();
  }
}
