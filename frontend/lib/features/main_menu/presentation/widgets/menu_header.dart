import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../domain/menu_snapshot.dart';
import '../providers/menu_providers.dart';

final class MenuHeader extends ConsumerWidget {
  const MenuHeader({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(menuProfileProvider);
    final wallet = ref.watch(menuWalletProvider);
    final count = ref.watch(menuSnapshotProvider
        .select((s) => s.asData?.value.unreadNotifications));
    final balance = menuInt(wallet, 'balance');
    return Column(children: [
      Row(children: [
        Expanded(
            child: InkWell(
          onTap: () => context.push('/profile'),
          borderRadius: BorderRadius.circular(22),
          child: Row(children: [
            CircleAvatar(
                radius: 23,
                backgroundColor: SplashColors.gold.withValues(alpha: 0.18),
                child: const Icon(Icons.face_rounded,
                    color: SplashColors.goldLight, size: 30)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('SARAYINA HOŞ GELDİN',
                      style: TextStyle(
                          color: SplashColors.textMuted,
                          letterSpacing: 1.5,
                          fontSize: 9)),
                  Text(menuText(profile, 'displayName') ?? 'Gezgin',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: SplashColors.eggCream,
                          fontFamily: 'serif',
                          fontSize: 21)),
                  if (menuText(profile, 'ageGroup') != null)
                    Text(menuText(profile, 'ageGroup')!,
                        style: const TextStyle(
                            color: SplashColors.textMuted, fontSize: 11)),
                ])),
          ]),
        )),
        IconButton(
            tooltip:
                count == null ? 'Bildirimler' : 'Bildirimler, $count okunmamış',
            onPressed: () => context.push('/notifications'),
            icon: Badge(
                isLabelVisible: count != null && count > 0,
                label: Text('$count'),
                child: const Icon(Icons.notifications_none_rounded,
                    color: SplashColors.goldLight))),
        IconButton(
            tooltip: 'Ayarlar',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined,
                color: SplashColors.goldLight)),
      ]),
      const SizedBox(height: 16),
      Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/diamonds'),
            style: OutlinedButton.styleFrom(
                side:
                    BorderSide(color: SplashColors.gold.withValues(alpha: 0.4)),
                foregroundColor: SplashColors.eggCream,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
            icon: const Icon(Icons.diamond_rounded,
                color: Color(0xFF5CC8F0), size: 22),
            label: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                child: Text(balance == null ? 'Elmas  —' : '$balance elmas',
                    key: ValueKey(balance),
                    style: const TextStyle(fontWeight: FontWeight.bold))),
          )),
    ]);
  }
}
