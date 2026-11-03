import 'package:flutter/material.dart';

import '../../../../core/theme/splash_colors.dart';
import '../widgets/settings_widgets.dart';

final class PurchaseHistoryPage extends StatelessWidget {
  const PurchaseHistoryPage({super.key});

  @override
  Widget build(BuildContext context) => _SettingsAuxScaffold(
        title: 'Satın Alma Geçmişi',
        child: Column(children: const [
          SettingsNote(
            text:
                'Dijital ürün işlemleri henüz mağaza hesabıyla doğrulanmıyor. Doğrulanmış geçmiş bağlandığında burada gösterilecek.',
            icon: Icons.receipt_long_outlined,
          ),
          SizedBox(height: 12),
          SettingsNote(
            text:
                'Fiziksel oyuncak siparişleri hesap hizmeti açıldığında ayrı bir listede yer alacak.',
            icon: Icons.local_shipping_outlined,
          ),
        ]),
      );
}

final class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) => const _SettingsAuxScaffold(
        title: 'Hesabı Sil',
        child: SettingsNote(
          text:
              'Bu cihazda doğrulanmış bir oyun hesabı bağlı değil. Hesap silme talebi; oturum doğrulaması, ebeveyn onayı ve sunucu veri silme süreci hazır olduğunda açılacak. Yerel önbelleği temizlemek hesap silme işlemi değildir.',
          icon: Icons.lock_outline,
        ),
      );
}

final class _SettingsAuxScaffold extends StatelessWidget {
  const _SettingsAuxScaffold({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? SplashColors.bgDeep : SplashColors.parchment;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontFamily: 'serif')),
        backgroundColor: background,
        foregroundColor: dark ? SplashColors.goldLight : SplashColors.bgDeep,
      ),
      body: SafeArea(
          child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: child,
          ))
        ],
      )),
    );
  }
}
