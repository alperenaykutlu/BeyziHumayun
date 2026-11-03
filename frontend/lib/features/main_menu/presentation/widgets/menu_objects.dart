import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'dragon_menu_game.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

/// Raster companions preserve the supplied SVG artwork. Painting them
/// avoids decoding thousands of vector paths on every menu frame.
final class MenuObject extends StatefulWidget {
  const MenuObject(
      {required this.label,
      required this.asset,
      required this.onTap,
      super.key});
  final String label;
  final String asset;
  final ValueChanged<Rect> onTap;
  @override
  State<MenuObject> createState() => _MenuObjectState();
}

final class _MenuObjectState extends State<MenuObject> {
  bool pressed = false;
  void _activate() {
    setState(() => pressed = false);
    if (ProviderScope.containerOf(context)
            .read(settingsProvider)
            .asData
            ?.value
            .enabled('haptics') ??
        true) {
      HapticFeedback.selectionClick();
    }
    final box = context.findRenderObject() as RenderBox;
    widget.onTap(box.localToGlobal(Offset.zero) & box.size);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => pressed = true),
          onTapCancel: () => setState(() => pressed = false),
          onTapUp: (_) => _activate(),
          child: AnimatedScale(
            scale: pressed ? .95 : 1,
            duration: Duration(
                milliseconds:
                    MediaQuery.disableAnimationsOf(context) ? 0 : 120),
            child: MenuIllustration(asset: widget.asset),
          ),
        ),
      );
}

final class CentralEggStage extends StatefulWidget {
  const CentralEggStage({required this.onPlay, super.key});
  final Future<void> Function(Rect) onPlay;
  @override
  State<CentralEggStage> createState() => _CentralEggStageState();
}

final class _CentralEggStageState extends State<CentralEggStage> {
  bool pressed = false;
  late final DragonMenuGame _game = DragonMenuGame();
  bool _opening = false;

  Future<void> _activate() async {
    if (_opening) return;
    _opening = true;
    setState(() => pressed = false);
    if (ProviderScope.containerOf(context)
            .read(settingsProvider)
            .asData
            ?.value
            .enabled('haptics') ??
        true) {
      HapticFeedback.lightImpact();
    }
    final box = context.findRenderObject() as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    try {
      _game.celebrate();
      if (!MediaQuery.disableAnimationsOf(context)) {
        await Future<void>.delayed(const Duration(milliseconds: 850));
      }
      if (mounted) await widget.onPlay(rect);
    } finally {
      _opening = false;
      if (mounted) _game.resumeIdle();
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Oyuna Gir',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => pressed = true),
          onTapCancel: () => setState(() => pressed = false),
          onTapUp: (_) => _activate(),
          child: AnimatedScale(
            scale: pressed ? .95 : 1,
            duration: Duration(
                milliseconds:
                    MediaQuery.disableAnimationsOf(context) ? 0 : 120),
            child: CentralEggArtwork(game: _game),
          ),
        ),
      );
}

/// Flame runs the motion sequence and renders the six Rive timelines.
final class CentralEggArtwork extends StatefulWidget {
  const CentralEggArtwork(
      {this.game, this.startWithCelebrate = false, super.key});
  final DragonMenuGame? game;
  final bool startWithCelebrate;

  @override
  State<CentralEggArtwork> createState() => _CentralEggArtworkState();
}

final class _CentralEggArtworkState extends State<CentralEggArtwork> {
  late final DragonMenuGame _game = widget.game ??
      DragonMenuGame(startWithCelebrate: widget.startWithCelebrate);

  @override
  Widget build(BuildContext context) {
    _game.paused = !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: GameWidget<DragonMenuGame>(
        game: _game,
        autofocus: false,
        loadingBuilder: (_) => const MenuIllustration(
          asset: 'assets/images/main_menu/oyunagir.webp',
        ),
      ),
    );
  }
}

final class MenuIllustration extends StatelessWidget {
  const MenuIllustration({required this.asset, super.key});
  final String asset;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ClipPath(
          clipper: _SourceArtifactClipper(asset),
          child: Image.asset(asset,
              fit: BoxFit.fill, filterQuality: FilterQuality.medium),
        ),
      );
}

/// Remove fragments inherited from neighboring illustrations in the source.
final class _SourceArtifactClipper extends CustomClipper<Path> {
  const _SourceArtifactClipper(this.asset);
  final String asset;
  @override
  Path getClip(Size size) {
    final path = Path()..fillType = PathFillType.evenOdd;
    path.addRect(Offset.zero & size);
    if (asset.contains('oyunagir.')) {
      path.addRect(Rect.fromLTWH(0, 0, size.width * .15, size.height * .28));
    } else if (asset.contains('istatistiklerim.')) {
      path.addRect(Rect.fromLTWH(
          size.width * .62, 0, size.width * .38, size.height * .16));
    } else if (asset.contains('ayarlar.')) {
      path.addRect(Rect.fromLTWH(0, 0, size.width * .06, size.height * .055));
    }
    return path;
  }

  @override
  bool shouldReclip(_SourceArtifactClipper oldClipper) =>
      oldClipper.asset != asset;
}
