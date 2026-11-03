import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../domain/menu_snapshot.dart';
import '../providers/menu_providers.dart';
import 'menu_surface.dart';

final class ToyRewardSummary extends ConsumerWidget {
  const ToyRewardSummary({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(menuToyProvider);
    final claims = menuInt(data, 'availableFreeToys');
    final areas = menuInt(data, 'claimedAreaUnlocks');
    final toys = menuInt(data, 'unlockedToyCount');
    final next = menuInt(data, 'nextUnlockEggCount');
    return MenuSurface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.card_giftcard_rounded,
            color: SplashColors.goldLight, size: 30),
        SizedBox(width: 12),
        Expanded(
            child: Text('Hümayun Hazinesi',
                style: TextStyle(
                    color: SplashColors.eggCream,
                    fontSize: 22,
                    fontFamily: 'serif'))),
      ]),
      const SizedBox(height: 14),
      if (claims != null && claims > 0)
        Text('Son kayıtta $claims ücretsiz oyuncak hakkı',
            style: const TextStyle(
                color: SplashColors.goldLight, fontWeight: FontWeight.bold))
      else
        const Text(
            '100 geçerli yumurta, yeni bir oyuncak seçme hakkına giden yol.',
            style: TextStyle(color: SplashColors.eggCream, height: 1.5)),
      const SizedBox(height: 10),
      if (areas != null)
        Text('$areas / 100 alan açıldı',
            style: const TextStyle(color: SplashColors.textMuted)),
      if (toys != null)
        Text('$toys / 1000 oyuncak erişilebilir',
            style: const TextStyle(color: SplashColors.textMuted)),
      if (next != null)
        Text('Sıradaki alan için $next yumurta',
            style: const TextStyle(color: SplashColors.textMuted)),
      if (data == null)
        const Text('Her 10 geçerli yumurtada yeni bir oyuncak alanı keşfet.',
            style: TextStyle(color: SplashColors.textMuted, height: 1.5)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: [
        TextButton.icon(
            onPressed: () => context.push('/toys'),
            icon: const Icon(Icons.storefront_outlined),
            label: const Text('Oyuncakları keşfet'),
            style:
                TextButton.styleFrom(foregroundColor: SplashColors.goldLight)),
        TextButton(
            onPressed: () => context.push('/rewards'),
            style: TextButton.styleFrom(foregroundColor: SplashColors.eggCream),
            child: const Text('Ödül merkezi')),
      ]),
      const Text('Ödül hakkı ve teslimat koşulları seçim sırasında doğrulanır.',
          style: TextStyle(
              color: SplashColors.textMuted, fontSize: 11, height: 1.5)),
    ]));
  }
}
