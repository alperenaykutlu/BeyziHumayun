import '../../../exit/game_exit.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../providers/menu_providers.dart';
import '../widgets/menu_objects.dart';
import '../widgets/palace_scene.dart';
import '../widgets/menu_transition_overlay.dart';

final class MainMenuPage extends ConsumerStatefulWidget {
  const MainMenuPage({super.key});
  @override
  ConsumerState<MainMenuPage> createState() => _MainMenuPageState();
}

final class _MainMenuPageState extends ConsumerState<MainMenuPage>
    with SingleTickerProviderStateMixin {
  bool navigating = false;
  bool entering = true;
  final _profileKey = GlobalKey();
  late final AnimationController _transition = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 680));
  Rect? _source;
  String? _transitionAsset;
  MenuTransitionKind? _transitionKind;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => entering = false);
    });
  }

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  Future<void> _open(String route, String asset, MenuTransitionKind kind,
      Rect globalRect) async {
    if (navigating) return;
    final safeTop = MediaQuery.paddingOf(context).top;
    setState(() {
      navigating = true;
      _source = globalRect.shift(Offset(0, -safeTop));
      _transitionAsset = asset;
      _transitionKind = kind;
    });
    try {
      _transition.duration = Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 200 : 680);
      await _transition.forward(from: 0);
      if (!mounted) return;
      final navigation = context.push<void>(route);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _transition.reset();
        setState(() {
          navigating = false;
          _transitionAsset = null;
          _transitionKind = null;
        });
      });
      await navigation;
      if (mounted) ref.invalidate(menuSnapshotProvider);
    } catch (_) {
      if (mounted) _message('Bu bölüm açılamadı. Tekrar deneyebilirsin.');
      if (mounted) {
        _transition.reset();
        setState(() {
          navigating = false;
          _transitionAsset = null;
          _transitionKind = null;
        });
      }
    }
  }

  void _profile() {
    final box = _profileKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _open('/profile', 'app.png', MenuTransitionKind.profile,
        box.localToGlobal(Offset.zero) & box.size);
  }

  void _message(String value) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: SplashColors.bgDeep,
        body: SafeArea(child: LayoutBuilder(builder: (context, bounds) {
          return Stack(children: [
            Positioned.fill(
                child: SingleChildScrollView(
              child: Center(
                  child: SizedBox(
                width: math.min(bounds.maxWidth, 480),
                height: math.max(bounds.maxHeight, 760),
                child: LayoutBuilder(builder: (context, stage) {
                  final w = stage.maxWidth;
                  final h = stage.maxHeight;
                  final sideWidth = w * .28;
                  final centerWidth = w * .43;
                  return Stack(children: [
                    const Positioned.fill(child: PalaceBackground()),
                    AnimatedOpacity(
                      opacity: entering && !reduced ? 0 : 1,
                      duration: Duration(milliseconds: reduced ? 0 : 850),
                      curve: Curves.easeOutCubic,
                      child: Stack(children: [
                        Positioned(
                          top: 10,
                          left: 10,
                          right: 10,
                          child: _PlayerHeader(
                              key: _profileKey, onProfile: _profile),
                        ),
                        Positioned(
                          top: h * .115,
                          left: 0,
                          right: 0,
                          child: const _RoyalTitleEmblem(),
                        ),
                        Positioned(
                          left: w * .005,
                          top: h * .29,
                          width: sideWidth,
                          height: sideWidth * 352 / 231,
                          child: MenuObject(
                              label: 'Oyuncaklar',
                              asset: 'assets/images/main_menu/oyuncaklar.webp',
                              onTap: (rect) => _open(
                                  '/toys',
                                  'assets/images/main_menu/oyuncaklar.webp',
                                  MenuTransitionKind.toys,
                                  rect)),
                        ),
                        Positioned(
                          right: w * .005,
                          top: h * .34,
                          width: sideWidth,
                          height: sideWidth * 178 / 169,
                          child: MenuObject(
                              label: 'Yumurta Koleksiyonu',
                              asset: 'eggs/yumurta.png',
                              onTap: (rect) => _open(
                                  '/egg-collection',
                                  'eggs/yumurta.png',
                                  MenuTransitionKind.collection,
                                  rect)),
                        ),
                        Positioned(
                          left: w * .005,
                          top: h * .73,
                          width: sideWidth,
                          height: sideWidth * 277 / 210,
                          child: MenuObject(
                              label: 'İstatistiklerim',
                              asset: 'eggs/istatistiklerim.png',
                              onTap: (rect) => _open(
                                  '/statistics',
                                  'eggs/istatistiklerim.png',
                                  MenuTransitionKind.statistics,
                                  rect)),
                        ),
                        Positioned(
                          right: w * .005,
                          top: h * .73,
                          width: sideWidth,
                          height: sideWidth * 228 / 162,
                          child: MenuObject(
                              label: 'Ayarlar',
                              asset: 'eggs/ayarlar.png',
                              onTap: (rect) => _open(
                                  '/settings',
                                  'eggs/ayarlar.png',
                                  MenuTransitionKind.settings,
                                  rect)),
                        ),
                        Positioned(
                          left: (w - centerWidth) / 2,
                          top: h * .45,
                          width: centerWidth,
                          height: centerWidth * 432 / 249,
                          child: CentralEggStage(
                              onPlay: (rect) => _open(
                                  '/game',
                                  'assets/images/main_menu/oyunagir.webp',
                                  MenuTransitionKind.play,
                                  rect)),
                        ),
                      ]),
                    ),
                  ]);
                }),
              )),
            )),
            if (_transitionAsset != null &&
                _transitionKind != null &&
                _source != null)
              Positioned.fill(
                  child: MenuTransitionOverlay(
                animation: _transition,
                source: _source!,
                asset: _transitionAsset!,
                kind: _transitionKind!,
              )),
          ]);
        })),
      ),
    );
  }
}

final class _RoyalTitleEmblem extends StatelessWidget {
  const _RoyalTitleEmblem();
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Beyz-i Hümayun',
        child: Column(children: [
          Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: SplashColors.burgundy,
                boxShadow: [
                  BoxShadow(color: SplashColors.goldLight, blurRadius: 12)
                ]),
            child: ClipOval(child: Image.asset('app.png', fit: BoxFit.cover)),
          ),
          const SizedBox(height: 2),
          const Text('BEYZ-İ HÜMAYUN',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontFamily: 'serif',
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                        color: SplashColors.outlineBrown,
                        blurRadius: 3,
                        offset: Offset(1, 2))
                  ])),
        ]),
      );
}

final class _PlayerHeader extends ConsumerWidget {
  const _PlayerHeader({required this.onProfile, super.key});
  final VoidCallback onProfile;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(menuSnapshotProvider).asData?.value;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: SplashColors.bgDeep.withValues(alpha: .88),
        border: Border.all(color: SplashColors.gold, width: 2),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Color(0x77000000), blurRadius: 10, offset: Offset(0, 5))
        ],
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: InkWell(
                  onTap: onProfile,
                  borderRadius: BorderRadius.circular(12),
                  child: Row(children: [
                    Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: SplashColors.crimson,
                            border: Border.all(
                                color: SplashColors.goldLight, width: 2)),
                        child: const Icon(Icons.face_rounded,
                            color: SplashColors.eggCream)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(snapshot?.displayName ?? 'Oyuncu',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: SplashColors.eggCream,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          Text(
                              snapshot?.playerLevel == null
                                  ? 'Seviye —'
                                  : 'Seviye ${snapshot!.playerLevel}',
                              style: const TextStyle(
                                  color: SplashColors.goldLight, fontSize: 11)),
                        ])),
                  ]))),
          const SizedBox(width: 6),
          _BalanceChip(
              icon: Icons.diamond_rounded,
              color: SplashColors.diamondCyan,
              amount: snapshot?.diamondBalance,
              label: 'Elmas',
              onTap: () => GoRouter.of(context).push('/diamonds')),
          const SizedBox(width: 6),
          _BalanceChip(
              icon: Icons.monetization_on_rounded,
              color: SplashColors.goldLight,
              amount: snapshot?.coinBalance,
              label: 'Coin'),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          const GameExitButton(),
          const Text('XP',
              style: TextStyle(color: SplashColors.goldLight, fontSize: 10)),
          const SizedBox(width: 8),
          Expanded(
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: snapshot?.levelProgress ?? 0,
                    minHeight: 5,
                    backgroundColor: SplashColors.outlineBrown,
                    valueColor:
                        const AlwaysStoppedAnimation(SplashColors.goldLight),
                  ))),
          const SizedBox(width: 6),
          Text(
              snapshot?.levelProgress == null
                  ? '—'
                  : '${(snapshot!.levelProgress! * 100).round()}%',
              style:
                  const TextStyle(color: SplashColors.eggCream, fontSize: 10)),
        ]),
      ]),
    );
  }
}

final class _BalanceChip extends StatelessWidget {
  const _BalanceChip(
      {required this.icon,
      required this.color,
      required this.amount,
      required this.label,
      this.onTap});
  final IconData icon;
  final Color color;
  final int? amount;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label ${amount ?? 'bilinmiyor'}',
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minWidth: 52, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                  color: SplashColors.burgundy,
                  border: Border.all(color: SplashColors.goldDark),
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 17),
                    Text(amount?.toString() ?? '—',
                        style: const TextStyle(
                            color: SplashColors.eggCream,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ]),
            )),
      );
}
