import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/splash_colors.dart';
import '../../main_menu/domain/menu_snapshot.dart';
import '../../main_menu/presentation/providers/menu_providers.dart';
import '../domain/toy_catalog.dart';
import 'toy_display_game.dart';

final class ToyCatalogPage extends ConsumerStatefulWidget {
  const ToyCatalogPage({super.key});
  @override
  ConsumerState<ToyCatalogPage> createState() => _ToyCatalogPageState();
}

final class _ToyCatalogPageState extends ConsumerState<ToyCatalogPage> {
  int current = 0;
  void select(int index) => setState(() => current = index % toyShelves.length);

  Widget label(String value, double size) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(value,
          style: TextStyle(
              color: SplashColors.eggCream,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
              fontSize: size,
              shadows: const [Shadow(color: Colors.black, blurRadius: 3)])));

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(menuSnapshotProvider).asData?.value;
    final eggs = menuInt(data?.collection, 'completedEggs');
    final opened = menuInt(data?.toys, 'claimedAreaUnlocks')?.clamp(0, 100);
    final claims = menuInt(data?.toys, 'availableFreeToys');
    final shelf = toyShelves[current];
    String count(ToyShelf item) =>
        opened == null ? '—' : '${(opened - item.firstArea + 1).clamp(0, 10)}';
    Widget place(double x, double y, double w, double h, Widget child) =>
        Positioned(left: x, top: y, width: w, height: h, child: child);
    Widget action(String name, VoidCallback tap, [Widget? child]) => Semantics(
        label: name,
        button: true,
        child: GestureDetector(
            behavior: HitTestBehavior.opaque, onTap: tap, child: child));
    final values = [
      eggs?.toString(),
      opened == null ? null : '$opened / 100',
      opened == null ? null : '${opened * 10} / 1.000',
      eggs == null ? null : '${eggsUntilNextArea(eggs)} Yumurta',
      claims?.toString()
    ];
    return Scaffold(
        backgroundColor: const Color(0xff281818),
        body: SafeArea(child: LayoutBuilder(builder: (context, bounds) {
          final height =
              math.max(bounds.maxWidth * 1312 / 1199, bounds.maxHeight);
          return SingleChildScrollView(
              child: SizedBox(
                  width: bounds.maxWidth,
                  height: height,
                  child: FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                          width: 1199,
                          height: 1312,
                          child: Stack(children: [
                            Positioned.fill(
                                child: Image.asset(
                                    'assets/images/toys/showroom.jpg',
                                    fit: BoxFit.fill,
                                    excludeFromSemantics: true)),
                            place(
                                30,
                                5,
                                110,
                                110,
                                action('Geri', () {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go('/main-menu');
                                  }
                                })),
                            place(
                                980,
                                0,
                                100,
                                110,
                                action('Yardım',
                                    () => context.push('/settings/help'))),
                            place(
                                1085,
                                0,
                                100,
                                110,
                                action('Ayarlar',
                                    () => context.push('/settings'))),
                            for (var i = 0; i < 5; i++)
                              place(
                                  [100, 326, 550, 770, 1000][i].toDouble(),
                                  204,
                                  145,
                                  39,
                                  Semantics(
                                      label: [
                                        'Kırılan yumurta',
                                        'Açılan alan',
                                        'Açılan oyuncak',
                                        'Sonraki alan',
                                        'Ücretsiz sipariş hakkı'
                                      ][i],
                                      child: label(values[i] ?? '—', 31))),
                            place(
                                231,
                                311,
                                119,
                                40,
                                label(
                                    'RAF ${shelf.number.toString().padLeft(2, '0')}',
                                    25)),
                            place(390, 311, 355, 40, label(shelf.name, 29)),
                            place(
                                765,
                                315,
                                273,
                                34,
                                label(
                                    'Açılan: ${count(shelf)} / 10   |   Toplam: 100',
                                    20)),
                            place(
                                162,
                                408,
                                886,
                                431,
                                const IgnorePointer(
                                    child: FittedBox(
                                        fit: BoxFit.fill,
                                        child: SizedBox(
                                            width: 590,
                                            height: 286,
                                            child: _ToyDisplays())))),
                            for (var n = 0; n < 10; n++)
                              place(
                                  164 + (n % 5) * 177,
                                  408 + (n ~/ 5) * 216,
                                  165,
                                  204,
                                  action(
                                      'Alan ${shelf.firstArea + n}',
                                      () => _showArea(context,
                                          ToyArea(shelf.firstArea + n), opened),
                                      Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Positioned(
                                                top: 13,
                                                width: 132,
                                                height: 132,
                                                child: AnimatedOpacity(
                                                    duration: MediaQuery
                                                            .disableAnimationsOf(
                                                                context)
                                                        ? Duration.zero
                                                        : const Duration(
                                                            milliseconds: 650),
                                                    opacity:
                                                        shelf.firstArea + n <=
                                                                (opened ?? 0)
                                                            ? 0
                                                            : 1,
                                                    child: const DecoratedBox(
                                                        decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            gradient:
                                                                RadialGradient(
                                                                    colors: [
                                                                  Color(
                                                                      0xbbcdd1d5),
                                                                  Color(
                                                                      0x99a7a9b5),
                                                                  Color(
                                                                      0x4876818b)
                                                                ]))))),
                                            Positioned(
                                                right: 12,
                                                top: 15,
                                                child: Icon(
                                                    shelf.firstArea + n <=
                                                            (opened ?? 0)
                                                        ? Icons.check_circle
                                                        : Icons.lock,
                                                    color: shelf.firstArea +
                                                                n <=
                                                            (opened ?? 0)
                                                        ? Colors
                                                            .lightGreenAccent
                                                        : SplashColors
                                                            .goldLight,
                                                    size: 30)),
                                            Positioned(
                                                bottom: 10,
                                                child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xff411b15),
                                                        border: Border.all(
                                                            color: SplashColors
                                                                .gold),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                12)),
                                                    child: Padding(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 15),
                                                        child: label(
                                                            '${shelf.firstArea + n}'
                                                                .padLeft(2, '0'),
                                                            22)))),
                                          ]))),
                            place(
                                10,
                                541,
                                100,
                                125,
                                action(
                                    'Önceki raf', () => select(current - 1))),
                            place(
                                1087,
                                541,
                                100,
                                125,
                                action(
                                    'Sonraki raf', () => select(current + 1))),
                            for (var i = 1; i <= 4; i++)
                              place(103, 868 + (i - 1) * 57, 1001, 56,
                                  Builder(builder: (context) {
                                final item = toyShelves[
                                    (current + i) % toyShelves.length];
                                return action(
                                    item.name,
                                    () => select(item.number - 1),
                                    Row(children: [
                                      SizedBox(
                                          width: 146,
                                          child: label(
                                              'RAF ${item.number.toString().padLeft(2, '0')}',
                                              23)),
                                      const SizedBox(width: 18),
                                      Icon(_shelfIcon(item.number),
                                          color: SplashColors.goldLight),
                                      const SizedBox(width: 14),
                                      Expanded(
                                          child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: label(item.name, 25))),
                                      label(
                                          'Açılan: ${count(item)} / 10   |   Toplam: 100',
                                          19),
                                      const SizedBox(width: 80)
                                    ]));
                              })),
                            place(50, 1169, 278, 125,
                                action('Raflar', () => select(0))),
                            place(330, 1169, 266, 125,
                                action('Katalog', () => catalog(opened))),
                            place(
                                604,
                                1169,
                                270,
                                125,
                                action(
                                    'Siparişlerim',
                                    () => context
                                        .push('/settings/purchase-history'))),
                            place(
                                879,
                                1169,
                                277,
                                125,
                                action(
                                    'Ödüller', () => context.push('/rewards'))),
                          ])))));
        })));
  }

  void catalog(int? opened) {
    var query = '';
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
            child: FractionallySizedBox(
                heightFactor: .75,
                child: StatefulBuilder(builder: (context, update) {
                  final areas = [for (var i = 1; i <= 100; i++) ToyArea(i)]
                      .where((a) =>
                          '${toyShelves[a.shelfNumber - 1].name} raf ${a.shelfNumber} alan ${a.number}'
                              .toLowerCase()
                              .contains(query))
                      .toList();
                  return Column(children: [
                    Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextField(
                            decoration: const InputDecoration(
                                labelText: 'Raf veya alan ara'),
                            onChanged: (s) =>
                                update(() => query = s.trim().toLowerCase()))),
                    Expanded(
                        child: areas.isEmpty
                            ? const Center(child: Text('Alan bulunamadı.'))
                            : ListView.builder(
                                itemCount: areas.length,
                                itemBuilder: (_, i) {
                                  final a = areas[i];
                                  return ListTile(
                                      title: Text(
                                          toyShelves[a.shelfNumber - 1].name),
                                      subtitle: Text('Cam Alan ${a.number}'),
                                      onTap: () {
                                        Navigator.pop(sheet);
                                        select(a.shelfNumber - 1);
                                        _showArea(this.context, a, opened);
                                      });
                                }))
                  ]);
                }))));
  }

  void _showArea(BuildContext context, ToyArea area, int? unlocked) {
    final shelf = toyShelves[area.shelfNumber - 1];
    final isUnlocked = unlocked != null && area.number <= unlocked;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SplashColors.bgDeep,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: .78,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Cam Alan ${area.number.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                      color: SplashColors.goldLight,
                      fontFamily: 'serif',
                      fontSize: 25)),
              const SizedBox(height: 4),
              Text(shelf.name,
                  style: const TextStyle(color: SplashColors.eggCream)),
              const SizedBox(height: 10),
              Text(
                isUnlocked
                    ? 'Son kayıtta açık · Ürün ve ödül uygunluğu doğrulanmalı.'
                    : 'Açılma hedefi: ${area.requiredEggs} geçerli yumurta · Durum doğrulanmalı.',
                style: const TextStyle(color: SplashColors.textMuted),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: LayoutBuilder(builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 720
                      ? 4
                      : constraints.maxWidth >= 480
                          ? 3
                          : 2;
                  return GridView.builder(
                    itemCount: 10,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: .9,
                    ),
                    itemBuilder: (context, index) {
                      final number = (area.number - 1) * 10 + index + 1;
                      return _ToySlot(
                        number: number,
                        icon: _shelfIcon(area.shelfNumber),
                        onTap: () => _showToy(
                            sheetContext, number, shelf, area, isUnlocked),
                      );
                    },
                  );
                }),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _showToy(BuildContext context, int number, ToyShelf shelf, ToyArea area,
      bool isUnlocked) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SplashColors.bgDeep,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  SplashColors.goldLight.withValues(alpha: .28),
                  SplashColors.burgundy,
                ]),
                border: Border.all(color: SplashColors.goldLight, width: 2),
              ),
              child: Icon(_shelfIcon(shelf.number),
                  size: 60, color: SplashColors.goldLight),
            ),
            const SizedBox(height: 16),
            Text('Oyuncak yeri ${number.toString().padLeft(4, '0')}',
                style: const TextStyle(
                    color: SplashColors.eggCream,
                    fontFamily: 'serif',
                    fontSize: 23)),
            const SizedBox(height: 8),
            Text('${shelf.name} · Cam Alan ${area.number}',
                style: const TextStyle(color: SplashColors.textMuted)),
            const SizedBox(height: 20),
            const Text(
              'Ürün görseli, adı, fiyatı, stok ve teslimat bilgileri henüz katalogdan yüklenmedi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.eggCream, height: 1.45),
            ),
            const SizedBox(height: 8),
            Text(
              isUnlocked
                  ? 'Bu alan son kayıtta açık. Ücretsiz ödül ve sipariş hakkı sunucuda doğrulanacak.'
                  : '${area.requiredEggs} geçerli yumurtada alan açılabilir. Doğrudan satın alma ürün bilgileri geldiğinde sunulacak.',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: SplashColors.textMuted, height: 1.4),
            ),
            FilledButton.icon(
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/order-form/$number');
                },
                icon: const Icon(Icons.mail_outline),
                label: const Text('Sipariş formunu önizle')),
          ])),
        ),
      ),
    );
  }
}

final class _ToyDisplays extends StatefulWidget {
  const _ToyDisplays();
  @override
  State<_ToyDisplays> createState() => _ToyDisplaysState();
}

final class _ToyDisplaysState extends State<_ToyDisplays> {
  final _game = ToyDisplayGame();

  @override
  Widget build(BuildContext context) {
    _game.paused = !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(child: GameWidget(game: _game, autofocus: false));
  }
}

final class _ToySlot extends StatelessWidget {
  const _ToySlot({
    required this.number,
    required this.icon,
    required this.onTap,
  });
  final int number;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: SplashColors.burgundy,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SplashColors.gold.withValues(alpha: .4)),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 42, color: SplashColors.goldLight),
            const SizedBox(height: 9),
            Text('Yer ${number.toString().padLeft(4, '0')}',
                style: const TextStyle(color: SplashColors.eggCream)),
            const Text('Ürün bekleniyor',
                style: TextStyle(color: SplashColors.textMuted, fontSize: 11)),
          ]),
        ),
      );
}

IconData _shelfIcon(int number) => switch (number) {
      1 => Icons.smart_toy_outlined,
      2 => Icons.directions_car_filled_outlined,
      3 => Icons.pets_outlined,
      4 => Icons.precision_manufacturing_outlined,
      5 => Icons.face_rounded,
      6 => Icons.extension_outlined,
      7 => Icons.cruelty_free_outlined,
      8 => Icons.school_outlined,
      9 => Icons.auto_awesome_outlined,
      _ => Icons.stars_outlined,
    };
