import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/splash_colors.dart';
import '../../main_menu/domain/menu_snapshot.dart';
import '../../main_menu/presentation/providers/menu_providers.dart';
import '../../toys/domain/toy_catalog.dart';

/// Read-only statistics view. Only server-validated dashboard fields are shown;
/// absent history is described as not recorded instead of being fabricated.
class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  String period = 'Tümü';

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(menuSnapshotProvider);
    return Scaffold(
      backgroundColor: SplashColors.bgDeep,
      appBar: AppBar(
        backgroundColor: SplashColors.bgDeep,
        foregroundColor: SplashColors.goldLight,
        title: const Text('İstatistiklerim'),
      ),
      body: snapshot.when(
        loading: () => const _StatisticsLoading(),
        error: (error, stack) =>
            _ErrorView(onRetry: () => ref.invalidate(menuSnapshotProvider)),
        data: (data) => RefreshIndicator(
          color: SplashColors.goldLight,
          onRefresh: () async => ref.invalidate(menuSnapshotProvider),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                sliver: SliverList.list(children: [
                  _hero(data),
                  const SizedBox(height: 14),
                  _overview(data),
                  const SizedBox(height: 22),
                  _sectionTitle(
                      'Yumurta arşivi', '13 tür ve nadirlik edisyonu'),
                  const SizedBox(height: 10),
                  _eggGrid(context, data),
                  const SizedBox(height: 22),
                  _sectionTitle('Bulmaca performansı', 'Beş oyun türü'),
                  const SizedBox(height: 10),
                  _puzzleTypes(),
                  const SizedBox(height: 22),
                  _sectionTitle('Oyun etkinliği',
                      'Dönem seçimi yalnızca görünümü etkiler'),
                  const SizedBox(height: 10),
                  _activity(data),
                  const SizedBox(height: 22),
                  _sectionTitle('Oyuncak koleksiyonu', 'İlerleme özeti'),
                  const SizedBox(height: 10),
                  _collection(data),
                  const SizedBox(height: 22),
                  _sectionTitle(
                      'Başarımlar', 'Saray yolculuğundaki dönüm noktaları'),
                  const SizedBox(height: 10),
                  _achievements(),
                  if (data.syncedAt != null) ...[
                    const SizedBox(height: 14),
                    Text(
                        'Son doğrulanmış senkronizasyon: ${_date(data.syncedAt!)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: SplashColors.textMuted, fontSize: 12)),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(MenuSnapshot data) {
    final eggs = menuInt(data.collection, 'totalEggsBroken');
    final puzzles = menuInt(data.profile, 'solvedPuzzleCount');
    final rate = menuInt(data.profile, 'successRate');
    final seconds = menuInt(data.profile, 'totalPlaySeconds');
    return _Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFF4E286F),
              child: Icon(Icons.person, color: SplashColors.goldLight)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(data.displayName ?? 'Sarayın kâşifi',
                  style: const TextStyle(
                      color: SplashColors.eggCream,
                      fontSize: 19,
                      fontWeight: FontWeight.bold))),
          const Icon(Icons.auto_awesome, color: SplashColors.goldLight),
        ]),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _heroStat('🥚', eggs?.toString() ?? '—', 'Tamamlanan yumurta'),
          _heroStat('🧩', puzzles?.toString() ?? '—', 'Çözülen bulmaca'),
          _heroStat('✦', rate == null ? '—' : '%$rate', 'Başarı oranı'),
          _heroStat('◷', seconds == null ? '—' : _duration(seconds),
              'Aktif oyun süresi'),
        ]),
        if (eggs == null && puzzles == null)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
                'Henüz doğrulanmış oyun kaydı yok. Oynadıkça istatistiklerin burada görünecek.',
                style: TextStyle(color: SplashColors.textMuted, height: 1.4)),
          ),
      ]),
    );
  }

  Widget _heroStat(String icon, String value, String label) => SizedBox(
        width: 145,
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(value,
                    style: const TextStyle(
                        color: SplashColors.goldLight,
                        fontSize: 19,
                        fontWeight: FontWeight.bold)),
                Text(label,
                    style: const TextStyle(
                        color: SplashColors.textMuted, fontSize: 11)),
              ])),
        ]),
      );

  Widget _overview(MenuSnapshot data) {
    final taps = menuInt(data.egg, 'tapCount');
    final solved = menuInt(data.profile, 'solvedPuzzleCount');
    final failed = menuInt(data.profile, 'failedPuzzleAttempts');
    final streak = menuInt(data.profile, 'bestStreak');
    return Wrap(spacing: 10, runSpacing: 10, children: [
      _metric('🥚', taps?.toString() ?? '—', 'Yumurta dokunuşu'),
      _metric('✓', solved?.toString() ?? '—', 'Çözülen bulmaca'),
      _metric('↻', failed?.toString() ?? '—', 'Yanlış deneme'),
      _metric('🔥', streak?.toString() ?? '—', 'En iyi seri'),
    ]);
  }

  Widget _metric(String icon, String value, String label) => SizedBox(
        width: (MediaQuery.sizeOf(context).width - 42) / 2,
        child: _Panel(
            child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: const TextStyle(
                    color: SplashColors.eggCream,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
            Text(label,
                style: const TextStyle(
                    color: SplashColors.textMuted, fontSize: 11))
          ])
        ])),
      );

  Widget _eggGrid(BuildContext context, MenuSnapshot data) {
    const entries = <(String, String, String)>[
      ('Ornitorenk', 'ornitorenk', 'Bronz'),
      ('Dragon', 'dragon', 'Gümüş'),
      ('Dragon', 'dragon', 'Altın'),
      ('Pterozor', 'prex', 'Altın'),
      ('Pterozor', 'prex', 'Elmas'),
      ('T-Rex', 'trex', 'Altın'),
      ('T-Rex', 'trex', 'Elmas'),
      ('Elephant Bird', 'elephantbird', 'Altın'),
      ('Elephant Bird', 'elephantbird', 'Elmas'),
      ('Anka', 'anka', 'Nadir'),
      ('Anka', 'anka', 'Yekta'),
      ('Ebabil', 'ebabil', 'Nadir'),
      ('Ebabil Yekta', 'ebabil', 'Yekta'),
    ];
    final breakdown = data.collection?['eggBreakdown'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.72,
          crossAxisSpacing: 9,
          mainAxisSpacing: 9),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final stats = breakdown is Map
            ? breakdown['${entry.$2}_${entry.$3.toLowerCase()}']
            : null;
        final completed = stats is Map ? stats['completedCount'] : null;
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showEgg(context, entry, stats),
          child: _Panel(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Image.asset('eggs/${entry.$2}.png',
                    width: 40,
                    height: 48,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.egg,
                        color: SplashColors.goldLight, size: 36)),
                const SizedBox(width: 7),
                Expanded(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(entry.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: SplashColors.eggCream,
                              fontWeight: FontWeight.bold)),
                      Text(entry.$3,
                          style: const TextStyle(
                              color: SplashColors.goldLight, fontSize: 12)),
                      Text(
                          completed is int
                              ? '$completed tamamlandı'
                              : 'Kişisel kayıt yok',
                          style: const TextStyle(
                              color: SplashColors.textMuted, fontSize: 10))
                    ])),
              ])),
        );
      },
    );
  }

  void _showEgg(
      BuildContext context, (String, String, String) entry, Object? stats) {
    final map = stats is Map ? stats : const <Object?, Object?>{};
    showModalBottomSheet<void>(
        context: context,
        backgroundColor: SplashColors.bgDeep,
        builder: (context) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Image.asset('eggs/${entry.$2}.png',
                            width: 62, height: 72, fit: BoxFit.contain),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.$1,
                                  style: const TextStyle(
                                      color: SplashColors.eggCream,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold)),
                              Text('${entry.$3} edisyonu',
                                  style: const TextStyle(
                                      color: SplashColors.goldLight))
                            ])
                      ]),
                      const SizedBox(height: 14),
                      _detail('Karşılaşma', map['encounterCount']),
                      _detail('Tamamlanma', map['completedCount']),
                      _detail('Geçerli dokunuş', map['totalValidTaps']),
                      _detail(
                          'Ortalama süre',
                          map['averageCompletionSeconds'] == null
                              ? null
                              : '${map['averageCompletionSeconds']} sn'),
                      const SizedBox(height: 10),
                      const Text(
                          'Bu yumurtaya ait doğrulanmış kişisel performans kaydı henüz mevcut değilse alanlar boş görünür.',
                          style: TextStyle(
                              color: SplashColors.textMuted, height: 1.4)),
                    ]))));
  }

  Widget _detail(String label, Object? value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(color: SplashColors.textMuted))),
        Text(value?.toString() ?? '—',
            style: const TextStyle(
                color: SplashColors.eggCream, fontWeight: FontWeight.w600))
      ]));

  Widget _puzzleTypes() => _Panel(
          child: Column(children: [
        for (final title in [
          'Matematiksel işlemler',
          'Bilgi ve kutu doldurma',
          'Kelime bulma',
          'Karışık harfler',
          'Çoktan seçmeli'
        ])
          ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.extension_rounded,
                  color: SplashColors.goldLight),
              title: Text(title,
                  style: const TextStyle(color: SplashColors.eggCream)),
              trailing: const Text('—',
                  style: TextStyle(color: SplashColors.textMuted)),
              subtitle: const Text('Henüz kayıt yok',
                  style:
                      TextStyle(color: SplashColors.textMuted, fontSize: 11))),
      ]));

  Widget _activity(MenuSnapshot data) => _Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(
            spacing: 6,
            children: ['Günlük', 'Haftalık', 'Aylık', 'Yıllık', 'Tümü']
                .map((item) => ChoiceChip(
                    label: Text(item),
                    selected: period == item,
                    onSelected: (_) => setState(() => period = item),
                    selectedColor: const Color(0xFF6B3B8E),
                    labelStyle: TextStyle(
                        color: period == item
                            ? SplashColors.eggCream
                            : SplashColors.textMuted)))
                .toList()),
        const SizedBox(height: 16),
        const SizedBox(
            height: 90,
            child: Center(
                child: Text('Bu dönem için etkinlik kaydı yok',
                    style: TextStyle(color: SplashColors.textMuted)))),
        const Divider(color: SplashColors.goldDark),
        const Text('Aktif gün  —     Elmas  —     Başarı  —',
            style: TextStyle(color: SplashColors.eggCream, fontSize: 12)),
      ]));

  Widget _collection(MenuSnapshot data) {
    final eggs = menuInt(data.collection, 'totalEggsBroken');
    final areas = eggs == null ? null : unlockedAreaCount(eggs);
    final toys = areas == null ? null : areas * 10;
    final earned = eggs == null ? null : eggs ~/ 100;
    final used = menuInt(data.toys, 'consumedRewardClaims');
    final available = menuInt(data.toys, 'availableFreeToys');
    final progress = areas == null ? 0.0 : areas / 100;
    return _Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${toys?.toString() ?? '—'} / 1.000 oyuncak alanı',
            style: const TextStyle(
                color: SplashColors.eggCream, fontWeight: FontWeight.bold)),
        Text('${(progress * 100).round()}%',
            style: const TextStyle(color: SplashColors.goldLight))
      ]),
      const SizedBox(height: 9),
      ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
              value: areas == null ? 0 : progress,
              minHeight: 10,
              backgroundColor: const Color(0xFF261833),
              color: SplashColors.goldLight)),
      const SizedBox(height: 12),
      Text(
          'Açık alan ${areas?.toString() ?? '—'} / 100     ·     Kilitli ${areas == null ? '—' : 100 - areas}',
          style: const TextStyle(color: SplashColors.textMuted)),
      Text(
          'Ödül hakkı kazanılan ${earned?.toString() ?? '—'}   ·   kullanılan ${used?.toString() ?? '—'}   ·   hazır ${available?.toString() ?? '—'}',
          style: const TextStyle(color: SplashColors.textMuted)),
      const SizedBox(height: 6),
      TextButton.icon(
          onPressed: () => context.push('/toys'),
          icon: const Icon(Icons.shelves),
          label: const Text('Oyuncak raflarını görüntüle')),
    ]));
  }

  Widget _achievements() => _Panel(
          child: Column(children: [
        for (final item in [
          ('İlk Çatlak', 'İlk yumurtanı tamamla', Icons.egg),
          ('Yumurtacı', '10 yumurta tamamla', Icons.egg_alt),
          ('Koleksiyoncu', '100 yumurta tamamla', Icons.shelves),
          ('Bilge', '100 bulmaca çöz', Icons.lightbulb),
          (
            'Kusursuz Seri',
            '20 doğru cevaba ulaş',
            Icons.local_fire_department
          ),
          ('Efsane Avcısı', 'İlk Yekta yumurtanı tamamla', Icons.auto_awesome),
          ('Hümayun Ustası', '1.000 yumurta tamamla', Icons.workspace_premium)
        ])
          ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(item.$3, color: SplashColors.textMuted),
              title: Text(item.$1,
                  style: const TextStyle(color: SplashColors.eggCream)),
              subtitle: Text(item.$2,
                  style: const TextStyle(color: SplashColors.textMuted)),
              trailing: const Icon(Icons.lock_outline,
                  size: 18, color: SplashColors.textMuted)),
        const Text(
            'Başarım durumları sunucu doğrulaması bağlandığında görüntülenecek.',
            style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      ]));

  Widget _sectionTitle(String title, String subtitle) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: SplashColors.goldLight,
                fontFamily: 'serif',
                fontSize: 21,
                fontWeight: FontWeight.bold)),
        Text(subtitle,
            style: const TextStyle(color: SplashColors.textMuted, fontSize: 12))
      ]);

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}';
  String _duration(int seconds) => seconds < 3600
      ? '${seconds ~/ 60} dk'
      : '${seconds ~/ 3600} sa ${seconds % 3600 ~/ 60} dk';
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: const Color(0xFF3B244A),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: SplashColors.goldDark.withValues(alpha: .8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x44000000), blurRadius: 10, offset: Offset(0, 4))
          ]),
      child: child);
}

class _StatisticsLoading extends StatelessWidget {
  const _StatisticsLoading();
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(18), children: [
        for (var i = 0; i < 5; i++)
          Container(
              height: i == 0 ? 150 : 96,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                  color: const Color(0xFF3B244A),
                  borderRadius: BorderRadius.circular(16)))
      ]);
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, color: SplashColors.goldLight, size: 48),
        const SizedBox(height: 12),
        const Text('İstatistikler yüklenemedi',
            style: TextStyle(color: SplashColors.eggCream)),
        TextButton(onPressed: onRetry, child: const Text('Yeniden dene'))
      ]));
}
