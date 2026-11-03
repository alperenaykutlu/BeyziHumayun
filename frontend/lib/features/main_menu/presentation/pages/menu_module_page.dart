import '../../../exit/game_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/splash_colors.dart';
import '../../domain/menu_snapshot.dart';
import '../providers/menu_providers.dart';
import '../widgets/menu_surface.dart';
import '../widgets/collection_summary.dart';
import '../widgets/toy_reward_summary.dart';
import '../widgets/menu_status.dart';

/// Entry surfaces show only available data; commerce and gameplay stay in their modules.
final class MenuModulePage extends ConsumerWidget {
  const MenuModulePage({required this.module, super.key});
  final String module;
  static const titles = {
    'game': 'Oyun Alanı',
    'collection': 'Yumurta Koleksiyonun',
    'toys': 'Oyuncak Hazinesi',
    'diamonds': 'Elmasların',
    'profile': 'Profilin',
    'statistics': 'İstatistiklerim',
    'rewards': 'Ödül Merkezi',
    'notifications': 'Bildirimler',
    'settings': 'Ayarlar',
    'history': 'Elmas Geçmişi'
  };
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(menuProfileProvider);
    final wallet = ref.watch(menuWalletProvider);
    return SingleChildScrollView(
      key: PageStorageKey('module-$module'),
      padding: const EdgeInsets.all(24),
      child: Center(
          child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(titles[module] ?? '',
              style: const TextStyle(
                  color: SplashColors.goldLight,
                  fontFamily: 'serif',
                  fontSize: 30)),
          const SizedBox(height: 24),
          const MenuStatus(),
          if (module == 'game')
            const MenuEmpty(
                icon: Icons.egg_rounded,
                message:
                    'Oyun alanı hazırlanıyor. Henüz oyun oturumu başlatılmadı.')
          else if (module == 'collection')
            const CollectionSummary()
          else if (module == 'toys' || module == 'rewards')
            const ToyRewardSummary()
          else if (module == 'diamonds')
            MenuSurface(
                child: Column(children: [
              const Icon(Icons.diamond_rounded,
                  color: Color(0xFF5CC8F0), size: 66),
              const SizedBox(height: 16),
              Text(menuInt(wallet, 'balance')?.toString() ?? '—',
                  style: const TextStyle(
                      color: SplashColors.eggCream, fontSize: 40)),
              const Text('Son bilinen bakiye',
                  style: TextStyle(color: SplashColors.textMuted)),
              const MenuEmpty(
                  message:
                      'Elmas kazanma ve satın alma seçenekleri hesabın doğrulandığında kullanılabilir.'),
              TextButton(
                  onPressed: () => context.push('/diamond-history'),
                  style: TextButton.styleFrom(
                      foregroundColor: SplashColors.goldLight),
                  child: const Text('Kullanım geçmişi')),
            ]))
          else if (module == 'profile')
            MenuSurface(
                child: Column(children: [
              const Icon(Icons.face_rounded,
                  color: SplashColors.goldLight, size: 65),
              const SizedBox(height: 16),
              Text(menuText(profile, 'displayName') ?? 'Hesabına hoş geldin',
                  style: const TextStyle(
                      color: SplashColors.eggCream,
                      fontSize: 22,
                      fontFamily: 'serif')),
              const SizedBox(height: 20),
              const MenuEmpty(
                  message: 'Hesap bilgilerin bağlandığında burada görünecek.'),
              TextButton(
                  onPressed: () => context.push('/settings'),
                  style: TextButton.styleFrom(
                      foregroundColor: SplashColors.goldLight),
                  child: const Text('Ayarlar')),
            ]))
          else if (module == 'statistics')
            const MenuEmpty(
                icon: Icons.bar_chart_rounded,
                message:
                    'Oyun istatistiklerin hazır olduğunda burada görünecek.')
          else if (module == 'settings')
            const MenuEmpty(
                icon: Icons.accessibility_new,
                message:
                    'Hareket ve yazı boyutu tercihlerin cihazının erişilebilirlik ayarlarından uygulanır.')
          else if (module == 'notifications')
            const MenuEmpty(
                icon: Icons.notifications_none_rounded,
                message:
                    'Hesabına ait bildirimler yüklendiğinde burada görünecek.')
          else
            const MenuEmpty(
                message:
                    'Doğrulanmış işlem geçmişin yüklendiğinde burada görünecek.'),
          if (module == 'toys')
            const MenuEmpty(
                icon: Icons.storefront_outlined,
                message:
                    'Oyuncak kataloğu henüz yüklenmedi. Stok ve teslimat bilgileri katalogda gösterilecek.'),
        ]),
      )),
    );
  }
}

final class MenuDetailPage extends StatelessWidget {
  const MenuDetailPage({required this.module, super.key});
  final String module;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: SplashColors.bgDeep,
        appBar: AppBar(
            backgroundColor: SplashColors.bgDeep,
            foregroundColor: SplashColors.goldLight,
            actions: [if (module == 'game') const GameExitButton()],
            title: Text(MenuModulePage.titles[module] ?? '')),
        body: SafeArea(child: MenuModulePage(module: module)),
      );
}
