import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/splash_colors.dart';
import '../../../onboarding/data/onboarding_profile_store.dart';
import '../../../onboarding/presentation/scenes/profile_scenes.dart';
import '../../data/notification_permission_repository.dart';
import '../providers/settings_provider.dart';
import '../widgets/settings_widgets.dart';
import 'settings_page.dart';

final class SettingsSectionPage extends ConsumerWidget {
  const SettingsSectionPage({required this.section, super.key});
  final String section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = settingsCategories.where((item) => item.id == section);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Ayar bulunamadı.')));
    }
    final category = matches.first;
    final settings = ref.watch(settingsProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? SplashColors.bgDeep : SplashColors.parchment;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title:
            Text(category.title, style: const TextStyle(fontFamily: 'serif')),
        backgroundColor: background,
        foregroundColor: dark ? SplashColors.goldLight : SplashColors.bgDeep,
      ),
      body: SafeArea(
          child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Icon(category.icon,
                        color:
                            dark ? SplashColors.goldLight : SplashColors.bgDeep,
                        size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(category.description,
                            style: TextStyle(
                                color: dark
                                    ? SplashColors.eggCream
                                    : SplashColors.bgDeep,
                                fontSize: 16))),
                  ]),
                  const SizedBox(height: 22),
                  if (const {'game', 'sound', 'notifications', 'appearance'}
                      .contains(section))
                    settings.when(
                      data: (state) => _preferences(context, ref, state),
                      loading: () => const Center(
                          child: CircularProgressIndicator(
                              color: SplashColors.goldLight)),
                      error: (_, __) => SettingsCard(
                        child: Column(children: [
                          const Text('Tercihler yüklenemedi.',
                              style: TextStyle(color: SplashColors.eggCream)),
                          TextButton(
                            onPressed: () => ref.invalidate(settingsProvider),
                            child: const Text('Tekrar dene',
                                style:
                                    TextStyle(color: SplashColors.goldLight)),
                          ),
                        ]),
                      ),
                    )
                  else
                    _information(context, ref),
                ]),
          ))
        ],
      )),
    );
  }

  Widget _preferences(
      BuildContext context, WidgetRef ref, SettingsState state) {
    Widget toggle(String key, IconData icon, String title, String subtitle) =>
        SettingsSwitch(
          icon: icon,
          title: title,
          subtitle: subtitle,
          value: state.enabled(key),
          onChanged: (value) async {
            final saved =
                await ref.read(settingsProvider.notifier).setFlag(key, value);
            if (context.mounted && !saved) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Tercih kaydedilemedi. Tekrar dene.')));
            }
          },
        );
    Widget group(List<Widget> rows) =>
        SettingsCard(child: Column(children: rows));
    return switch (section) {
      'game' =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SettingsNote(
              text:
                  'Soru zorluğu yaş grubuna ve ilerlemeye göre sistem tarafından belirlenir. Buradan değiştirilemez.'),
          const SizedBox(height: 12),
          const SettingsNote(
              text:
                  'Bu tercihler cihazında saklanır. Oyun sahnesi açıldığında soru akışı ve ipuçları tarafından uygulanacak.'),
          const SizedBox(height: 12),
          group([
            toggle('autoNextQuestion', Icons.skip_next_outlined,
                'Otomatik sonraki soru', 'Yanıttan sonra akış sürsün'),
            toggle('questionTransitions', Icons.animation_outlined,
                'Soru geçiş animasyonları', 'Sahneler arasında hafif hareket'),
            toggle('showHints', Icons.lightbulb_outline, 'İpuçlarını göster',
                'Oyun içi yönlendirmeleri gör'),
            toggle('voiceGuidance', Icons.record_voice_over_outlined,
                'Sesli yönlendirme', 'Oyun anlatımı için tercih'),
            toggle('haptics', Icons.vibration_outlined,
                'Dokunma geri bildirimi', 'Oyun içi titreşim'),
            toggle('tutorials', Icons.school_outlined, 'Eğitim açıklamaları',
                'İlk kullanım ipuçlarını göster'),
          ]),
          const SizedBox(height: 12),
          SettingsCard(
              child: SettingsEntry(
            icon: Icons.replay_outlined,
            title: 'Tanıtımı yeniden izle',
            subtitle: 'Oyun ilerlemen korunur',
            onTap: () => context.go('/onboarding?replay=1'),
          )),
        ]),
      'sound' => Column(children: [
          const SettingsNote(
              text:
                  'Ana menü müziği ve dokunma titreşimi hemen uygulanır. Ses efektleri ile sesli yönlendirme oyun sahnesi bağlandığında kullanılacak.'),
          const SizedBox(height: 12),
          group([
            toggle('masterSound', Icons.volume_up_outlined, 'Tüm sesler',
                'Uygulama sesini aç veya kapat'),
            toggle('backgroundMusic', Icons.music_note_outlined,
                'Arka plan müziği', 'Ana menü müziğini yönet'),
            toggle('soundEffects', Icons.graphic_eq_outlined, 'Ses efektleri',
                'Oyun efektleri için tercih'),
            toggle('voiceGuidance', Icons.record_voice_over_outlined,
                'Sesli yönlendirme', 'Oyun anlatımı için tercih'),
            toggle('haptics', Icons.vibration_outlined, 'Titreşim',
                'Dokunma geri bildirimi'),
            toggle('reducedMotion', Icons.motion_photos_off_outlined,
                'Azaltılmış hareket', 'Sürekli ve uzun animasyonları azalt'),
          ]),
        ]),
      'notifications' => Column(children: [
          const SettingsNote(
              text:
                  'Bildirim gönderimi henüz bağlı değil. Bu seçenekler gelecekteki kategoriler için cihazında saklanır; gönderim saatleri sistem tarafından belirlenir.'),
          const SizedBox(height: 12),
          const _NotificationPermissionCard(),
          const SizedBox(height: 12),
          group([
            toggle('gameReminders', Icons.alarm_outlined, 'Oyun hatırlatmaları',
                'İsteğe bağlı hatırlatmalar'),
            toggle('rewardNotifications', Icons.card_giftcard_outlined,
                'Ödül bildirimleri', 'Ödül durumları'),
            toggle('orderNotifications', Icons.local_shipping_outlined,
                'Sipariş bildirimleri', 'Sipariş durumları'),
            toggle('systemAnnouncements', Icons.campaign_outlined,
                'Sistem duyuruları', 'Önemli uygulama bilgileri'),
          ]),
        ]),
      'appearance' =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SettingsCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Tema',
                    style: TextStyle(
                        color: SplashColors.goldLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 17)),
                const SizedBox(height: 10),
                for (final option in const [
                  (value: 'system', label: 'Sistem'),
                  (value: 'light', label: 'Açık'),
                  (value: 'dark', label: 'Koyu'),
                ])
                  ListTile(
                    leading: Icon(
                      state.themeMode == option.value
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: SplashColors.goldLight,
                    ),
                    title: Text(option.label,
                        style: const TextStyle(color: SplashColors.eggCream)),
                    contentPadding: EdgeInsets.zero,
                    onTap: () async {
                      final saved = await ref
                          .read(settingsProvider.notifier)
                          .setTheme(option.value);
                      if (context.mounted && !saved) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Tema tercihi kaydedilemedi.')));
                      }
                    },
                  ),
              ])),
          const SizedBox(height: 12),
          const SettingsNote(
              text:
                  'Dil: Türkçe. Diğer dillerin çevirileri tamamlandığında burada seçilebilir.'),
        ]),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _information(BuildContext context, WidgetRef ref) => switch (section) {
        'account' => const _AccountSection(),
        'privacy' => const _PrivacySection(),
        'parental' => const _ParentalSection(),
        'premium' => const _PremiumSection(),
        'data' => const _DataSection(),
        'help' => const _HelpSection(),
        'about' => const _AboutSection(),
        _ => const SizedBox.shrink(),
      };
}

final notificationPermissionRepositoryProvider =
    Provider<NotificationPermissionRepository>(
        (ref) => NotificationPermissionRepository());
final notificationPermissionStatusProvider = FutureProvider<PermissionStatus>(
    (ref) => ref.read(notificationPermissionRepositoryProvider).status());

final class _NotificationPermissionCard extends ConsumerStatefulWidget {
  const _NotificationPermissionCard();
  @override
  ConsumerState<_NotificationPermissionCard> createState() =>
      _NotificationPermissionCardState();
}

final class _NotificationPermissionCardState
    extends ConsumerState<_NotificationPermissionCard>
    with WidgetsBindingObserver {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _request(PermissionStatus status) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final repository = ref.read(notificationPermissionRepositoryProvider);
      if (status.isPermanentlyDenied || status.isRestricted) {
        await repository.openDeviceSettings();
      } else {
        await repository.request();
      }
      ref.invalidate(notificationPermissionStatusProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Bildirim izni kontrol edilemedi. Tekrar dene.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(notificationPermissionStatusProvider);
    return SettingsCard(
        child: status.when(
      loading: () => const SettingsEntry(
        icon: Icons.notifications_active_outlined,
        title: 'Cihaz bildirim izni',
        subtitle: 'Kontrol ediliyor…',
        trailing: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: SplashColors.goldLight)),
      ),
      error: (_, __) => const SettingsNote(
          text: 'Bildirim izni okunamadı. Bu sayfayı yeniden açıp dene.'),
      data: (value) => SettingsEntry(
        icon: Icons.notifications_active_outlined,
        title: 'Cihaz bildirim izni',
        subtitle: value.isGranted
            ? 'Cihaz izin verdi'
            : value.isPermanentlyDenied || value.isRestricted
                ? 'Cihaz ayarlarından açılabilir'
                : 'Henüz izin verilmedi',
        trailing: _busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: SplashColors.goldLight))
            : Icon(
                value.isGranted
                    ? Icons.check_circle_outline
                    : Icons.chevron_right,
                color: SplashColors.goldLight),
        onTap: value.isGranted || _busy ? null : () => _request(value),
      ),
    ));
  }
}

final class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(settingsProfileProvider);
    final data = profile.asData?.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SettingsCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Misafir Oyuncu',
            style: TextStyle(
                color: SplashColors.eggCream,
                fontFamily: 'serif',
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
            data == null
                ? 'Profil okunuyor…'
                : '${data.age} yaş · ${data.age <= 12 ? '7–12' : data.age < 18 ? '13–17' : '18+'} yaş grubu · Yaş bilgisi salt okunur',
            style: const TextStyle(color: SplashColors.textMuted)),
        if (data?.gender != null) ...[
          const SizedBox(height: 8),
          Text(data!.gender == 'male' ? 'Cinsiyet: Erkek' : 'Cinsiyet: Kadın',
              style: const TextStyle(color: SplashColors.textMuted)),
        ],
        if (data?.localStartedAt != null) ...[
          const SizedBox(height: 8),
          Text(
              'Bu cihazda başlangıç: ${MaterialLocalizations.of(context).formatMediumDate(data!.localStartedAt!)}',
              style: const TextStyle(color: SplashColors.textMuted)),
        ],
        const SizedBox(height: 8),
        const Text(
            'Play Games: demo profil · Hesap bağlantısı henüz etkin değil',
            style: TextStyle(color: SplashColors.goldLight, fontSize: 12)),
      ])),
      const SizedBox(height: 12),
      const _ToyPreferencesEditor(),
      const SizedBox(height: 12),
      const SettingsNote(
          text:
              'Kullanıcı adı, fotoğraf, oturum kapatma ve hesap silme işlemleri hesap hizmeti bağlandığında açılacak. Yaş bilgisi normal profil düzenlemesiyle değiştirilemez.'),
    ]);
  }
}

final class _ToyPreferencesEditor extends ConsumerStatefulWidget {
  const _ToyPreferencesEditor();

  @override
  ConsumerState<_ToyPreferencesEditor> createState() =>
      _ToyPreferencesEditorState();
}

final class _ToyPreferencesEditorState
    extends ConsumerState<_ToyPreferencesEditor> {
  final _store = OnboardingProfileStore();
  final Set<String> _selected = {};
  Future<void> _writes = Future<void>.value();
  int? _age;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await _store.read();
      if (!mounted) return;
      setState(() {
        _age = profile.age;
        _selected.addAll(profile.interests);
      });
    } catch (_) {
      if (mounted) setState(() => _age = 18);
    }
  }

  void _toggle(String id, bool selected) {
    final previous = Set<String>.of(_selected);
    setState(() {
      if (selected) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
    final snapshot = Set<String>.of(_selected);
    final revision = ++_revision;
    _writes = _writes.then((_) async {
      try {
        await _store.saveInterests(snapshot);
        if (mounted) ref.invalidate(settingsProfileProvider);
      } catch (_) {
        if (!mounted) return;
        if (_revision == revision) {
          setState(() {
            _selected
              ..clear()
              ..addAll(previous);
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Oyuncak tercihleri kaydedilemedi.')));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_age == null) return const SizedBox.shrink();
    return SettingsCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Oyuncak tercihlerin',
          style: TextStyle(
              color: SplashColors.goldLight,
              fontWeight: FontWeight.bold,
              fontSize: 17)),
      const SizedBox(height: 6),
      const Text('Birden fazla seçebilirsin',
          style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final interest in interestsForAge(_age!))
          FilterChip(
            label: Text(interest.label),
            selected: _selected.contains(interest.id),
            onSelected: (value) => _toggle(interest.id, value),
          ),
      ]),
    ]));
  }
}

final class _PrivacySection extends StatelessWidget {
  const _PrivacySection();
  @override
  Widget build(BuildContext context) => Column(children: [
        const SettingsNote(
            text:
                'Şu anda yaş, cinsiyet, oyuncak tercihleri ve uygulama ayarları bu cihazda saklanır. Firebase ve hesap senkronizasyonu başlatılmadı.'),
        const SizedBox(height: 12),
        const SettingsNote(
            text:
                'Konum ve NFC izni istenmez. Çocuklara ait verilerin ve reklam gizliliğinin yönetimi, hesap altyapısı ve ebeveyn doğrulamasıyla birlikte açılacak.'),
        const SizedBox(height: 12),
        const SettingsNote(
            text:
                'Kişiselleştirilmiş reklam ve isteğe bağlı analiz şu anda kapalıdır. Bu ayarlar çocuk güvenliği ve açık rıza altyapısı hazır olmadan açılmaz.',
            icon: Icons.privacy_tip_outlined),
        const SizedBox(height: 12),
        SettingsCard(
            child: SettingsEntry(
          icon: Icons.delete_outline,
          title: 'Hesabı silme',
          subtitle: 'Güvenli silme sürecinin durumunu gör',
          onTap: () => context.push('/settings/delete-account'),
        )),
      ]);
}

final class _ParentalSection extends StatelessWidget {
  const _ParentalSection();
  @override
  Widget build(BuildContext context) => const SettingsNote(
      text:
          'Ebeveyn doğrulaması henüz bağlı değil. Satın alma, çocuk verisi ve hesap silme izinleri doğrulama altyapısı tamamlanmadan bu ekranda açılamaz.',
      icon: Icons.lock_outline);
}

final class _PremiumSection extends StatelessWidget {
  const _PremiumSection();
  @override
  Widget build(BuildContext context) => Column(children: [
        const SettingsNote(
            text:
                'Premium ve satın alma durumu henüz doğrulanamıyor. Üyelik bilgileri mağaza bağlantısı açıldığında burada görünecek.',
            icon: Icons.workspace_premium_outlined),
        const SizedBox(height: 12),
        SettingsCard(
            child: SettingsEntry(
          icon: Icons.receipt_long_outlined,
          title: 'Satın alma geçmişi',
          subtitle: 'Dijital ve fiziksel işlemlerin durumunu gör',
          onTap: () => context.push('/settings/purchase-history'),
        )),
      ]);
}

final _deviceConnectionProvider = FutureProvider<List<ConnectivityResult>>(
    (ref) => Connectivity().checkConnectivity());

final class _DataSection extends ConsumerWidget {
  const _DataSection();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(_deviceConnectionProvider);
    return Column(children: [
      const SettingsNote(
          text:
              'Yerel onboarding ve tercih kayıtları bu cihazda tutulur. Bulut senkronizasyonu henüz etkin değil; son eşitleme zamanı bulunmuyor.'),
      const SizedBox(height: 12),
      SettingsCard(
          child: SettingsEntry(
        icon: Icons.wifi_outlined,
        title: 'Cihaz ağ bağlantısı',
        subtitle: connection.when(
          data: (types) {
            if (types.isEmpty || types.contains(ConnectivityResult.none)) {
              return 'Ağ bağlantısı yok';
            }
            final names = <String>[
              if (types.contains(ConnectivityResult.wifi)) 'Wi-Fi',
              if (types.contains(ConnectivityResult.mobile)) 'Mobil veri',
              if (types.contains(ConnectivityResult.ethernet)) 'Ethernet',
              if (types.contains(ConnectivityResult.vpn)) 'VPN',
            ];
            return '${names.isEmpty ? 'Ağ bağlantısı var' : names.join(', ')} · İnternet erişimi doğrulanmadı';
          },
          loading: () => 'Kontrol ediliyor...',
          error: (_, __) => 'Ağ durumu okunamadı',
        ),
        trailing: const Icon(Icons.refresh, color: SplashColors.goldLight),
        onTap: () => ref.invalidate(_deviceConnectionProvider),
      )),
      const SizedBox(height: 12),
      SettingsCard(
          child: SettingsEntry(
        icon: Icons.cleaning_services_outlined,
        title: 'Görsel önbelleğini temizle',
        subtitle: 'Oyun ilerlemesi ve tercihler korunur',
        onTap: () {
          PaintingBinding.instance.imageCache.clear();
          PaintingBinding.instance.imageCache.clearLiveImages();
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Görsel önbelleği temizlendi.')));
        },
      )),
    ]);
  }
}

final class _HelpSection extends StatelessWidget {
  const _HelpSection();
  @override
  Widget build(BuildContext context) => SettingsCard(
          child: Column(children: const [
        _HelpQuestion(
            question: 'Nasıl oynanır?',
            answer: 'Yumurtayı kırıp gelen bulmacayı çözerek ilerlersin.'),
        _HelpQuestion(
            question: 'Yumurtalar nasıl değerlenir?',
            answer:
                'Doğru cevaplarla sorular zorlaşır, yumurtalar değerlenir.'),
        _HelpQuestion(
            question: 'Hangi bulmacalar var?',
            answer:
                'Matematiksel işlemler, bilgi soruları, Wordle, karışık harfler ve şıklı sorular bulunur.'),
        _HelpQuestion(
            question: 'Elmaslar ne işe yarar?',
            answer:
                'Elmaslar oyunun belirli anlarında yardımcı olur. Başlangıçta 25 elmas tanıtılır; kullanım kuralları ilgili oyun ekranında açıklanır.'),
        _HelpQuestion(
            question: 'Oyuncak seçimi ne zaman açılır?',
            answer:
                '100 yumurtalık yolculuk sonunda oyuncak seçme hakkı tanıtılır. Teslimat koşulları ilgili alanda açıklanır.'),
        _HelpQuestion(
            question: 'Oyuncak siparişi nasıl izlenir?',
            answer:
                'Sipariş ve teslimat bağlantısı henüz etkin değil. Açıldığında durum bilgisi hesap alanında gösterilecek.'),
        _HelpQuestion(
            question: 'Premium durumumu nerede görürüm?',
            answer:
                'Premium ve Satın Almalar bölümünde. Durum mağaza hesabıyla doğrulanana kadar üyelik gösterilmez.'),
        _HelpQuestion(
            question: 'Hesabım nasıl korunur?',
            answer:
                'Hesap bağlantısı, ebeveyn doğrulaması ve güvenli hesap işlemleri hazırlanıyor. Şu anda tercihler bu cihazda tutuluyor.'),
      ]));
}

final class _HelpQuestion extends StatelessWidget {
  const _HelpQuestion({required this.question, required this.answer});
  final String question;
  final String answer;
  @override
  Widget build(BuildContext context) => ExpansionTile(
        title: Text(question,
            style: const TextStyle(color: SplashColors.eggCream)),
        iconColor: SplashColors.goldLight,
        collapsedIconColor: SplashColors.goldLight,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(answer,
                style: const TextStyle(color: SplashColors.textMuted)),
          )
        ],
      );
}

final class _AboutSection extends ConsumerWidget {
  const _AboutSection();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(appPackageInfoProvider);
    return Column(children: [
      SettingsCard(
          child: Column(children: [
        const Icon(Icons.egg_outlined, color: SplashColors.goldLight, size: 48),
        const SizedBox(height: 8),
        const Text('Pinyata',
            style: TextStyle(
                color: SplashColors.eggCream,
                fontFamily: 'serif',
                fontSize: 23)),
        const SizedBox(height: 5),
        Text(
            packageInfo.when(
              data: (info) =>
                  'Sürüm ${info.version} · Yapı ${info.buildNumber}',
              loading: () => 'Sürüm okunuyor…',
              error: (_, __) => 'Sürüm bilgisi alınamadı',
            ),
            style: const TextStyle(color: SplashColors.textMuted)),
      ])),
      const SizedBox(height: 12),
      SettingsCard(
          child: SettingsEntry(
        icon: Icons.article_outlined,
        title: 'Açık kaynak lisansları',
        subtitle: 'Uygulamada kullanılan paketler',
        onTap: () =>
            showLicensePage(context: context, applicationName: 'Pinyata'),
      )),
      const SizedBox(height: 12),
      const SettingsNote(
          text:
              'Kullanım koşulları, gizlilik politikası ve destek bağlantıları yayınlandığında bu bölümden açılacak.'),
    ]);
  }
}
