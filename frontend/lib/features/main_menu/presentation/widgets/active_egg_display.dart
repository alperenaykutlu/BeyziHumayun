import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../../../core/widgets/buttons/golden_button.dart';
import '../../../onboarding/presentation/widgets/scene_art.dart';
import '../../domain/menu_snapshot.dart';
import '../providers/menu_providers.dart';

final class ActiveEggDisplay extends ConsumerStatefulWidget {
  const ActiveEggDisplay({super.key});
  @override
  ConsumerState<ActiveEggDisplay> createState() => _ActiveEggDisplayState();
}

final class _ActiveEggDisplayState extends ConsumerState<ActiveEggDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  bool _busy = false;
  String? _error;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.stop();
      _idle.value = 0;
    } else if (!_idle.isAnimating) {
      _idle.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (_busy) return;
    final userId = ref.read(menuUserIdProvider);
    if (userId == null) {
      context.push('/authentication');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final location = await ref.read(gameEntryProvider).resumeOrStart(userId);
      if (mounted) await context.push(location);
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Oyun şu anda açılamıyor. Tekrar deneyebilirsin.');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(menuSnapshotProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final egg = ref.watch(menuEggProvider);
    final taps = menuInt(egg, 'tapCount');
    final required = menuInt(egg, 'tapRequirement');
    final progress = taps != null && required != null && required > 0
        ? (taps / required).clamp(0.0, 1.0)
        : null;
    const types = {
      'ornitorenk': 'Ornitorenk',
      'dragon': 'Ejderha',
      'pterozor': 'Pterozor',
      't-rex': 'T-Rex',
      'elephant-bird': 'Fil Kuşu',
      'anka': 'Anka',
      'ebabil': 'Ebabil'
    };
    const tiers = {
      'bronz': 'Bronz',
      'gumus': 'Gümüş',
      'altin': 'Altın',
      'elmas': 'Elmas',
      'nadir': 'Nadir',
      'yekta': 'Yekta'
    };
    final type = types[menuText(egg, 'eggTypeId')];
    final tier = tiers[menuText(egg, 'difficultyId')];
    return Column(children: [
      Text(egg == null ? 'YOLCULUĞUN SENİ BEKLİYOR' : 'MACERA DEVAM EDİYOR',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: SplashColors.gold, fontSize: 11, letterSpacing: 2.4)),
      const SizedBox(height: 12),
      Text(type == null ? 'Her yumurtada\nyeni bir dünya.' : '$type Yumurtası',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: SplashColors.eggCream,
              fontSize: 32,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
              height: 1.15)),
      const SizedBox(height: 12),
      if (egg != null)
        Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              if (tier != null) _label('$tier kademe'),
              if (menuInt(egg, 'currentCycleEggCount') != null)
                _label('Yumurta #${menuInt(egg, 'currentCycleEggCount')}'),
              if (menuInt(egg, 'cycleNumber') != null)
                _label('Koleksiyon ${menuInt(egg, 'cycleNumber')}'),
              if (menuText(egg, 'provinceName') != null)
                _label(menuText(egg, 'provinceName')!),
            ]),
      SizedBox(
          height: 290,
          child: Stack(alignment: Alignment.center, children: [
            Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      SplashColors.gold.withValues(alpha: 0.18),
                      Colors.transparent
                    ]))),
            Positioned(
                bottom: 18,
                child: Container(
                    width: 200,
                    height: 32,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        gradient: const LinearGradient(colors: [
                          Color(0xFF7C441C),
                          SplashColors.gold,
                          Color(0xFF7C441C)
                        ]),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ]))),
            Semantics(
                image: true,
                label: egg == null
                    ? 'Dekoratif saray yumurtası; henüz aktif yumurta yok'
                    : '$type yumurtası',
                child: ExcludeSemantics(
                    child: AnimatedBuilder(
                        animation: _idle,
                        child: RepaintBoundary(
                            child: RoyalEgg(
                                size: 180,
                                cracks: (menuInt(egg, 'currentCrackStage') ?? 0)
                                    .clamp(0, 3))),
                        builder: (context, child) => Transform.translate(
                            offset:
                                Offset(0, math.sin(_idle.value * math.pi) * -8),
                            child: Transform.rotate(
                                angle: math.sin(_idle.value * math.pi) * 0.018,
                                child: child))))),
          ])),
      if (progress != null) ...[
        Semantics(
            label: 'Yumurta ilerlemesi, $taps / $required dokunuş',
            child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                color: SplashColors.goldLight,
                backgroundColor: SplashColors.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8))),
        const SizedBox(height: 10),
        Text('$taps / $required dokunuş · %${(progress * 100).round()}',
            style:
                const TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      ] else
        const Text(
            'İlk yumurtan ve ilerlemen hesabınla birlikte burada görünecek.',
            textAlign: TextAlign.center,
            style: TextStyle(color: SplashColors.textMuted, height: 1.5)),
      const SizedBox(height: 20),
      GoldenButton(
          label: egg == null ? 'Maceraya Başla' : 'Oyuna Devam Et',
          icon: Icons.play_arrow_rounded,
          onPressed: _busy ? null : _play,
          busy: _busy),
      if (_error != null)
        Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
                liveRegion: true,
                child: Text(_error!,
                    style: const TextStyle(color: SplashColors.eggCream)))),
    ]);
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(color: SplashColors.goldLight, fontSize: 12));
}
