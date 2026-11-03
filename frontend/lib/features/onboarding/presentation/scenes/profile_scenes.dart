import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_panel.dart';

typedef ToyInterest = ({String id, String label, IconData icon});

List<ToyInterest> interestsForAge(int age) {
  if (age <= 12) {
    return const [
      (id: 'toy_cars', label: 'Oyuncak arabalar', icon: Icons.toys_outlined),
      (
        id: 'pretend_play',
        label: 'Evcilik oyunları',
        icon: Icons.cottage_outlined
      ),
      (
        id: 'card_games',
        label: 'UNO ve kart oyunları',
        icon: Icons.style_outlined
      ),
      (id: 'building', label: 'Yapı setleri', icon: Icons.view_module_outlined),
      (id: 'plush', label: 'Peluş oyuncaklar', icon: Icons.smart_toy_outlined),
      (id: 'puzzles', label: 'Yapbozlar', icon: Icons.extension_outlined),
    ];
  }
  if (age < 18) {
    return const [
      (
        id: 'joystick',
        label: 'Joystick ve oyunlar',
        icon: Icons.sports_esports_outlined
      ),
      (
        id: 'model_cars',
        label: 'Model arabalar',
        icon: Icons.directions_car_outlined
      ),
      (id: 'strategy', label: 'Strateji oyunları', icon: Icons.casino_outlined),
      (id: 'model_kits', label: 'Model setleri', icon: Icons.build_outlined),
      (
        id: 'sports',
        label: 'Spor ekipmanları',
        icon: Icons.sports_basketball_outlined
      ),
      (id: 'tech', label: 'Teknoloji', icon: Icons.headphones_outlined),
    ];
  }
  return const [
    (
      id: 'daily_needs',
      label: 'İhtiyaç malzemeleri',
      icon: Icons.shopping_bag_outlined
    ),
    (id: 'home', label: 'Ev ve yaşam', icon: Icons.chair_outlined),
    (id: 'tech_adult', label: 'Teknoloji', icon: Icons.devices_outlined),
    (id: 'books', label: 'Kitaplar', icon: Icons.menu_book_outlined),
    (id: 'travel', label: 'Seyahat ürünleri', icon: Icons.luggage_outlined),
    (id: 'hobbies', label: 'Hobi setleri', icon: Icons.palette_outlined),
  ];
}

final class AgeSelectionScene extends StatefulWidget {
  const AgeSelectionScene(
      {required this.age,
      required this.onChanged,
      required this.onChangeEnd,
      super.key});
  final int age;
  final ValueChanged<int> onChanged;
  final VoidCallback onChangeEnd;
  @override
  State<AgeSelectionScene> createState() => _AgeSelectionSceneState();
}

final class _AgeSelectionSceneState extends State<AgeSelectionScene> {
  double _drag = 0;
  int? _dragAge;
  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 24),
        ScenePanel(
            child: Column(children: [
          const Icon(Icons.cake_outlined,
              color: SplashColors.goldLight, size: 40),
          const SizedBox(height: 24),
          Semantics(
            label: 'Yaş',
            value: '${widget.age}',
            increasedValue: '${(widget.age + 1).clamp(7, 100)}',
            decreasedValue: '${(widget.age - 1).clamp(7, 100)}',
            onIncrease: () => widget.onChanged((widget.age + 1).clamp(7, 100)),
            onDecrease: () => widget.onChanged((widget.age - 1).clamp(7, 100)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (_) {
                _drag = 0;
                _dragAge = widget.age;
              },
              onHorizontalDragUpdate: (details) {
                _drag += details.delta.dx;
                final next = ((_dragAge ?? widget.age) - (_drag / 34).round())
                    .clamp(7, 100);
                if (next != widget.age) widget.onChanged(next);
              },
              onHorizontalDragEnd: (_) {
                _dragAge = null;
                widget.onChangeEnd();
              },
              child: Column(children: [
                SizedBox(
                    height: 75,
                    child: Row(children: [
                      for (var offset = -4; offset <= 4; offset++)
                        Expanded(
                            child: Center(
                                child: (widget.age + offset < 7 ||
                                        widget.age + offset > 100)
                                    ? const SizedBox.shrink()
                                    : FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text('${widget.age + offset}',
                                            style: TextStyle(
                                                color: offset == 0
                                                    ? SplashColors.goldLight
                                                    : SplashColors.eggCream
                                                        .withValues(
                                                            alpha:
                                                                offset.abs() >=
                                                                        3
                                                                    ? .45
                                                                    : .85),
                                                fontSize: offset == 0
                                                    ? 50
                                                    : offset.abs() == 1
                                                        ? 25
                                                        : 17,
                                                fontWeight: offset == 0
                                                    ? FontWeight.w800
                                                    : FontWeight.w600))))),
                    ])),
                const Icon(Icons.arrow_drop_up_rounded,
                    color: SplashColors.goldLight, size: 40),
              ]),
            ),
          ),
          const Text('Yaşını seçmek için sayıları kaydır',
              style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
        ])),
        const SizedBox(height: 18),
        const Text('Kaydırmayı bırakınca devam edeceğiz',
            style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      ]);
}

final class ToyInterestScene extends StatelessWidget {
  const ToyInterestScene({
    required this.age,
    required this.selected,
    required this.onToggle,
    super.key,
  });

  final int age;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final interests = interestsForAge(age);
    final selectedItems =
        interests.where((item) => selected.contains(item.id)).toList();
    return Column(children: [
      const Text('Birden fazla bulut seçebilirsin',
          style: TextStyle(color: SplashColors.eggCream, fontSize: 13)),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cloudWidth = (width - 12) / 2;
        return SizedBox(
          height: 580,
          child: Stack(children: [
            const Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Text('SEÇTİĞİN BULUTLAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: SplashColors.goldLight,
                      fontSize: 11,
                      letterSpacing: 1.4)),
            ),
            Positioned(
              top: 42,
              left: 12,
              right: 12,
              child: Container(
                  height: 224,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: SplashColors.gold.withValues(alpha: .35)),
                    borderRadius: BorderRadius.circular(24),
                    color: SplashColors.bgDeep.withValues(alpha: .32),
                  )),
            ),
            const Positioned(
              top: 283,
              left: 0,
              right: 0,
              child: Text('DOKUN VE YUKARI UÇUR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: SplashColors.textMuted,
                      fontSize: 11,
                      letterSpacing: 1.4)),
            ),
            for (var index = 0; index < interests.length; index++)
              AnimatedPositioned(
                key: ValueKey(interests[index].id),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                left: ((selected.contains(interests[index].id)
                            ? selectedItems.indexWhere(
                                (item) => item.id == interests[index].id)
                            : index) %
                        2) *
                    (cloudWidth + 12),
                top: selected.contains(interests[index].id)
                    ? 54 +
                        (selectedItems.indexWhere(
                                    (item) => item.id == interests[index].id) ~/
                                2) *
                            68
                    : 316 + (index ~/ 2) * 78,
                width: cloudWidth,
                height: 66,
                child: Semantics(
                  button: true,
                  selected: selected.contains(interests[index].id),
                  child: GestureDetector(
                    onTap: () => onToggle(interests[index].id),
                    child: CustomPaint(
                      painter: _CloudPainter(
                          selected: selected.contains(interests[index].id)),
                      child: Center(
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                            Icon(interests[index].icon,
                                color: selected.contains(interests[index].id)
                                    ? SplashColors.bgDeep
                                    : SplashColors.goldLight,
                                size: 19),
                            const SizedBox(width: 5),
                            Flexible(
                                child: Text(interests[index].label,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    style: TextStyle(
                                      color:
                                          selected.contains(interests[index].id)
                                              ? SplashColors.bgDeep
                                              : SplashColors.eggCream,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ))),
                          ])),
                    ),
                  ),
                ),
              ),
          ]),
        );
      }),
      const SizedBox(height: 12),
      const Text('Son seçiminden 5 saniye sonra devam edeceğiz',
          textAlign: TextAlign.center,
          style: TextStyle(color: SplashColors.textMuted, fontSize: 12)),
    ]);
  }
}

final class GenderSelectionScene extends StatelessWidget {
  const GenderSelectionScene({required this.onSelect, super.key});
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 16),
        for (final option in const [
          (value: 'male', label: 'Erkek', icon: Icons.male),
          (value: 'female', label: 'Kadın', icon: Icons.female),
        ]) ...[
          Semantics(
            button: true,
            label: option.label,
            child: InkWell(
              onTap: () => onSelect(option.value),
              borderRadius: BorderRadius.circular(24),
              child: ScenePanel(
                  child: Row(children: [
                Icon(option.icon, color: SplashColors.goldLight, size: 38),
                const SizedBox(width: 20),
                Text(option.label,
                    style: const TextStyle(
                        color: SplashColors.eggCream,
                        fontFamily: 'serif',
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const Spacer(),
                const Icon(Icons.arrow_forward_ios,
                    color: SplashColors.goldLight, size: 18),
              ])),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ]);
}

final class PlayGamesScene extends StatelessWidget {
  const PlayGamesScene({
    required this.onConnect,
    required this.onSkip,
    required this.busy,
    this.playerName,
    this.error,
    super.key,
  });
  final VoidCallback onConnect;
  final VoidCallback onSkip;
  final bool busy;
  final String? playerName;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 16),
        ScenePanel(
            child: Column(children: [
          const Icon(Icons.sports_esports,
              color: SplashColors.goldLight, size: 64),
          const SizedBox(height: 20),
          Text(
              playerName == null
                  ? 'Play Games oyuncu profili'
                  : 'Demo: $playerName',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: SplashColors.eggCream,
                  fontSize: 20,
                  fontFamily: 'serif',
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text(
              'Gerçek Play Games bağlantısı yakında. Şimdi demo profiliyle devam et.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.textMuted, fontSize: 13)),
          if (error != null) ...[
            const SizedBox(height: 16),
            Text(error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: SplashColors.eggCream, fontSize: 13)),
          ],
        ])),
        const SizedBox(height: 26),
        if (busy)
          const CircularProgressIndicator(color: SplashColors.goldLight)
        else
          _GoldButton(
              label:
                  playerName == null ? 'Demo profilini aç' : 'Maceraya başla',
              onPressed: onConnect),
        const SizedBox(height: 8),
        TextButton(
            onPressed: busy ? null : onSkip,
            child: const Text('Şimdilik geç',
                style: TextStyle(color: SplashColors.eggCream))),
      ]);
}

final class _GoldButton extends StatelessWidget {
  const _GoldButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: SplashColors.goldLight,
          foregroundColor: SplashColors.bgDeep,
          minimumSize: const Size(220, 52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      );
}

final class _CloudPainter extends CustomPainter {
  const _CloudPainter({required this.selected});
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * .16, h * .83)
      ..quadraticBezierTo(-w * .01, h * .83, w * .025, h * .56)
      ..quadraticBezierTo(w * .03, h * .35, w * .22, h * .33)
      ..quadraticBezierTo(w * .27, h * .04, w * .47, h * .1)
      ..quadraticBezierTo(w * .62, -h * .02, w * .73, h * .28)
      ..quadraticBezierTo(w * .96, h * .24, w * .98, h * .53)
      ..quadraticBezierTo(w * 1.02, h * .83, w * .83, h * .83)
      ..close();
    canvas.drawShadow(path, Colors.black, 4, false);
    canvas.drawPath(
        path,
        Paint()
          ..color = selected
              ? SplashColors.goldLight
              : SplashColors.bgDeep.withValues(alpha: .93));
    canvas.drawPath(
        path,
        Paint()
          ..color = SplashColors.gold.withValues(alpha: selected ? 1 : .72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    final sparkle = Paint()
      ..color = SplashColors.goldLight.withValues(alpha: selected ? .45 : .18);
    canvas.drawCircle(Offset(w * .33, h * .23), math.min(w, h) * .035, sparkle);
  }

  @override
  bool shouldRepaint(_CloudPainter oldDelegate) =>
      selected != oldDelegate.selected;
}
