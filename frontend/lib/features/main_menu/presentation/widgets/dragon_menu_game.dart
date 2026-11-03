import 'package:flame/game.dart';
import 'package:flame_rive/flame_rive.dart';
import 'package:flutter/painting.dart';
import 'package:rive/rive.dart' as rive;

/// Flame chooses the motion; the actual poses and timing live in the Rive file.
enum DragonMotion { idle, walk, climb, turn, fly, celebrate }

final class DragonMenuGame extends FlameGame {
  DragonMenuGame({this.startWithCelebrate = false});

  final bool startWithCelebrate;
  rive.File? _file;
  rive.Artboard? _artboard;
  _AnimatedDragon? _dragon;
  DragonMotion _motion = DragonMotion.idle;
  double _elapsed = 0;

  static const _sequence = [
    DragonMotion.idle,
    DragonMotion.walk,
    DragonMotion.climb,
    DragonMotion.turn,
    DragonMotion.fly,
  ];
  static const _seconds = [2.0, 1.5, 2.0, 1.5, 2.5];

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _file = await rive.File.asset(
      'rive/main_menu/build/menu_play_stage.riv',
      riveFactory: rive.Factory.flutter,
    );
    if (_file == null) return;
    _artboard = await loadArtboard(_file!);
    _dragon = _AnimatedDragon(artboard: _artboard!, size: size.clone());
    await add(_dragon!);
    _setMotion(startWithCelebrate || _motion == DragonMotion.celebrate
        ? DragonMotion.celebrate
        : DragonMotion.idle);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _dragon?.size = size.clone();
  }

  void celebrate() {
    _setMotion(DragonMotion.celebrate);
  }

  void resumeIdle() => _setMotion(DragonMotion.idle);

  void _setMotion(DragonMotion motion) {
    _motion = motion;
    _elapsed = 0;
    _dragon?.play(motion.name);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_dragon == null) return;
    _elapsed += dt;
    if (_motion == DragonMotion.celebrate) {
      if (_elapsed >= 1.5) _setMotion(DragonMotion.idle);
      return;
    }
    final index = _sequence.indexOf(_motion);
    if (index >= 0 && _elapsed >= _seconds[index]) {
      _setMotion(_sequence[(index + 1) % _sequence.length]);
    }
  }

  @override
  void onDispose() {
    _dragon?.disposeAnimation();
    _artboard?.dispose();
    _file?.dispose();
    super.onDispose();
  }
}

final class _AnimatedDragon extends RiveComponent {
  _AnimatedDragon({required super.artboard, required super.size});

  rive.Animation? _animation;

  void play(String name) {
    _animation?.dispose();
    _animation = artboard.animationNamed(name);
    _animation?.time = 0;
    _animation?.apply();
  }

  void disposeAnimation() => _animation?.dispose();

  @override
  void update(double dt) {
    _animation?.advanceAndApply(dt);
    super.update(dt);
  }
}
