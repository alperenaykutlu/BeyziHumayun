import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/splash_colors.dart';
import '../providers/menu_providers.dart';

final class MenuStatus extends ConsumerWidget {
  const MenuStatus({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(menuSnapshotProvider);
    final uid = ref.watch(menuUserIdProvider);
    String? message;
    if (snapshot.hasError) {
      message = 'Kayıtların okunamadı. Tekrar deneyebilirsin.';
    } else if (snapshot.asData?.value.issues.isNotEmpty ?? false) {
      message =
          'Bazı bilgiler okunamadı. Diğer alanları kullanmaya devam edebilirsin.';
    } else if (snapshot.asData?.value.syncedAt case final DateTime time) {
      message =
          'Son kayıt: ${time.day}.${time.month}.${time.year} · Bakiye ve ödüller henüz yeniden doğrulanmadı.';
    } else if (uid == null && !snapshot.isLoading) {
      message =
          'İlerlemeni görmek ve macerana başlamak için hesabına giriş yap.';
    }
    if (message == null) return const SizedBox.shrink();
    return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
              padding: EdgeInsets.only(top: 2),
              child:
                  Icon(Icons.info_outline, color: SplashColors.gold, size: 17)),
          const SizedBox(width: 9),
          Expanded(
              child: Text(message,
                  style: const TextStyle(
                      color: SplashColors.textMuted,
                      fontSize: 12,
                      height: 1.5))),
          if (snapshot.hasError ||
              (snapshot.asData?.value.issues.isNotEmpty ?? false))
            IconButton(
                tooltip: 'Yeniden yükle',
                onPressed: () => ref.invalidate(menuSnapshotProvider),
                icon: const Icon(Icons.refresh, color: SplashColors.gold)),
        ]));
  }
}

final class MenuSkeleton extends StatelessWidget {
  const MenuSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Ana menü yükleniyor',
      child: Column(children: [
        for (final height in [60.0, 300.0, 130.0, 140.0])
          Container(
              height: height,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: SplashColors.gold.withValues(alpha: 0.08),
                  borderRadius:
                      BorderRadius.circular(height == 300 ? 120 : 24))),
      ]));
}
