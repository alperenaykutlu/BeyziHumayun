import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/theme/splash_colors.dart';
import '../../../onboarding/data/onboarding_profile_store.dart';
import '../providers/settings_provider.dart';
import '../widgets/settings_widgets.dart';

typedef SettingsCategory = ({
  String id,
  String title,
  IconData icon,
  String description,
});

const settingsCategories = <SettingsCategory>[
  (
    id: 'account',
    title: 'Hesap ve Profil',
    icon: Icons.person_outline,
    description: 'Profilin ve oyuncak tercihlerin'
  ),
  (
    id: 'game',
    title: 'Oyun Ayarları',
    icon: Icons.extension_outlined,
    description: 'İpuçları ve oyun akışı'
  ),
  (
    id: 'sound',
    title: 'Ses ve Animasyon',
    icon: Icons.music_note_outlined,
    description: 'Müzik, ses ve hareket'
  ),
  (
    id: 'notifications',
    title: 'Bildirim Ayarları',
    icon: Icons.notifications_none,
    description: 'Bildirim kategorileri'
  ),
  (
    id: 'appearance',
    title: 'Görünüm ve Dil',
    icon: Icons.palette_outlined,
    description: 'Tema ve dil tercihleri'
  ),
  (
    id: 'privacy',
    title: 'Gizlilik ve Güvenlik',
    icon: Icons.shield_outlined,
    description: 'Veriler ve hesap güvenliği'
  ),
  (
    id: 'parental',
    title: 'Ebeveyn Kontrolü',
    icon: Icons.family_restroom,
    description: 'Çocuk hesabı koruması'
  ),
  (
    id: 'premium',
    title: 'Premium ve Satın Almalar',
    icon: Icons.workspace_premium_outlined,
    description: 'Üyelik ve işlem durumu'
  ),
  (
    id: 'data',
    title: 'Veri ve Senkronizasyon',
    icon: Icons.sync_outlined,
    description: 'Yerel kayıt ve bulut durumu'
  ),
  (
    id: 'help',
    title: 'Yardım ve Destek',
    icon: Icons.help_outline,
    description: 'Oyun hakkında yardım'
  ),
  (
    id: 'about',
    title: 'Uygulama Hakkında',
    icon: Icons.info_outline,
    description: 'Sürüm ve lisanslar'
  ),
];

final settingsProfileProvider =
    FutureProvider<OnboardingProfile>((ref) => OnboardingProfileStore().read());
final appPackageInfoProvider =
    FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

final class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(settingsProfileProvider);
    final settings = ref.watch(settingsProvider);
    final packageInfo = ref.watch(appPackageInfoProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? SplashColors.bgDeep : SplashColors.parchment;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Ayarlar', style: TextStyle(fontFamily: 'serif')),
        backgroundColor: background,
        foregroundColor: dark ? SplashColors.goldLight : SplashColors.bgDeep,
      ),
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey('settings-main-list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileSummary(profile: profile),
                    if (profile.hasError) ...[
                      const SizedBox(height: 10),
                      SettingsCard(
                          child: SettingsEntry(
                        icon: Icons.refresh,
                        title: 'Profil okunamadı',
                        subtitle: 'Yerel profil bilgilerini yeniden yükle',
                        onTap: () => ref.invalidate(settingsProfileProvider),
                      )),
                    ],
                    const SizedBox(height: 22),
                    if (settings.hasError) ...[
                      SettingsCard(
                          child: SettingsEntry(
                        icon: Icons.refresh,
                        title: 'Tercihler yüklenemedi',
                        subtitle: 'Yeniden dene',
                        onTap: () => ref.invalidate(settingsProvider),
                      )),
                      const SizedBox(height: 12),
                    ],
                    Text('TERCİHLERİN',
                        style: TextStyle(
                            color: dark
                                ? SplashColors.goldLight
                                : SplashColors.bgDeep,
                            letterSpacing: 1.8,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    for (final category in settingsCategories) ...[
                      SettingsCard(
                          child: SettingsEntry(
                        icon: category.icon,
                        title: category.title,
                        subtitle: _summary(category.id, settings.asData?.value),
                        onTap: () => context.push('/settings/${category.id}'),
                      )),
                      const SizedBox(height: 10),
                    ],
                    SettingsCard(
                        child: Column(children: [
                      const SettingsEntry(
                        icon: Icons.logout,
                        title: 'Oturumu kapat',
                        subtitle: 'Hesap oturumu bağlandığında açılacak',
                        trailing: Icon(Icons.lock_outline,
                            color: SplashColors.textMuted),
                      ),
                      SettingsEntry(
                        icon: Icons.delete_outline,
                        title: 'Hesabı sil',
                        subtitle: 'Silme sürecinin durumunu gör',
                        onTap: () => context.push('/settings/delete-account'),
                      ),
                    ])),
                    const SizedBox(height: 12),
                    Text(
                      packageInfo.when(
                        data: (info) =>
                            'Sürüm ${info.version} (${info.buildNumber})',
                        loading: () => 'Sürüm okunuyor…',
                        error: (_, __) => 'Sürüm bilgisi alınamadı',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: dark
                              ? SplashColors.textMuted
                              : SplashColors.outlineBrown,
                          fontSize: 12),
                    ),
                  ]),
            )),
          ],
        ),
      ),
    );
  }

  String _summary(String section, SettingsState? state) => switch (section) {
        'sound' => state == null
            ? 'Tercihler yükleniyor…'
            : state.enabled('masterSound')
                ? 'Ses açık'
                : 'Ses kapalı',
        'appearance' => state == null
            ? 'Tercihler yükleniyor…'
            : 'Tema: ${switch (state.themeMode) {
                'light' => 'Açık',
                'dark' => 'Koyu',
                _ => 'Sistem'
              }} · Türkçe',
        'notifications' => 'Kategorileri yönet',
        'data' => 'Yerel kayıt etkin',
        _ => settingsCategories
            .firstWhere((item) => item.id == section)
            .description,
      };
}

final class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile});
  final AsyncValue<OnboardingProfile> profile;

  @override
  Widget build(BuildContext context) {
    final data = profile.asData?.value;
    final age = data?.age;
    final ageGroup = age == null
        ? 'Yaş bilgisi bekleniyor'
        : age <= 12
            ? '7–12 yaş'
            : age < 18
                ? '13–17 yaş'
                : '18+ yaş';
    return SettingsCard(
        child: Row(children: [
      const CircleAvatar(
        radius: 30,
        backgroundColor: SplashColors.gold,
        child: Icon(Icons.person, color: SplashColors.bgDeep, size: 34),
      ),
      const SizedBox(width: 16),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Misafir Oyuncu',
            style: TextStyle(
                color: SplashColors.eggCream,
                fontFamily: 'serif',
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(age == null ? ageGroup : '$age yaş · $ageGroup',
            style:
                const TextStyle(color: SplashColors.textMuted, fontSize: 12)),
        if (data?.localStartedAt != null) ...[
          const SizedBox(height: 5),
          Text(
              'Bu cihazda başlangıç: ${MaterialLocalizations.of(context).formatMediumDate(data!.localStartedAt!)}',
              style:
                  const TextStyle(color: SplashColors.textMuted, fontSize: 12)),
        ],
        const SizedBox(height: 5),
        const Text('Premium durumu doğrulanmadı',
            style: TextStyle(color: SplashColors.goldLight, fontSize: 12)),
      ])),
    ]));
  }
}
