import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../domain/menu_snapshot.dart';
import '../providers/menu_providers.dart';
import 'menu_surface.dart';

final class CollectionSummary extends ConsumerWidget {
  const CollectionSummary({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(menuCollectionProvider);
    final count = menuInt(data, 'completedEggs');
    final total = menuInt(data, 'totalEggsBroken');
    final cycle = menuInt(data, 'cycleNumber');
    return MenuSurface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.egg_outlined, color: SplashColors.goldLight),
        const SizedBox(width: 10),
        const Expanded(
            child: Text('Yumurta Koleksiyonun',
                style: TextStyle(
                    color: SplashColors.eggCream,
                    fontSize: 20,
                    fontFamily: 'serif'))),
        IconButton(
            tooltip: 'Koleksiyonunu aç',
            onPressed: () => context.push('/collection'),
            icon: const Icon(Icons.arrow_forward_rounded,
                color: SplashColors.gold)),
      ]),
      const SizedBox(height: 12),
      if (count == null || cycle == null)
        const Text(
            'Her tamamlanan yumurta koleksiyonuna yeni bir iz bırakır. İlerlemen burada saklanacak.',
            style: TextStyle(color: SplashColors.textMuted, height: 1.5))
      else ...[
        Wrap(spacing: 20, runSpacing: 8, children: [
          Text('KOLEKSİYON $cycle',
              style: const TextStyle(
                  color: SplashColors.textMuted, letterSpacing: 1)),
          Text('$count / 100',
              style: const TextStyle(
                  color: SplashColors.goldLight, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 14),
        TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (count / 100).clamp(0.0, 1.0)),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 600),
            builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                semanticsLabel: 'Aktif koleksiyon, $count / 100 yumurta',
                color: SplashColors.goldLight,
                backgroundColor: SplashColors.gold.withValues(alpha: 0.15),
                minHeight: 8,
                borderRadius: BorderRadius.circular(8))),
        const SizedBox(height: 12),
        Text(
            count >= 100
                ? 'Koleksiyon tamamlandı!'
                : '${100 - count} yumurta kaldı',
            style: const TextStyle(color: SplashColors.eggCream)),
        if (total != null)
          Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Tüm koleksiyonlarda toplam: $total yumurta',
                  style: const TextStyle(
                      color: SplashColors.textMuted, fontSize: 12))),
      ],
    ]));
  }
}
