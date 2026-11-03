import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_parsing/path_parsing.dart';
import '../../../../core/theme/splash_colors.dart';
import '../widgets/scene_panel.dart';

final class ProvinceScene extends StatefulWidget {
  const ProvinceScene({super.key});
  @override
  State<ProvinceScene> createState() => _ProvinceSceneState();
}

final class _ProvinceSceneState extends State<ProvinceScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4500),
  );
  List<_CityShape>? _cities;

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  Future<void> _loadCities() async {
    final svg = await rootBundle.loadString('assets/images/turkey_colored.svg');
    final cities = <_CityShape>[];
    for (final tag in RegExp(r'<path\b[^>]*>').allMatches(svg)) {
      final source = tag.group(0)!;
      final pathData = RegExp(r'\bd="([^"]+)"').firstMatch(source)?.group(1);
      final fill =
          RegExp(r'\bfill="#([0-9a-fA-F]{6})"').firstMatch(source)?.group(1);
      if (pathData == null || fill == null) continue;
      final path = Path();
      writeSvgPathDataToPath(pathData, _FlutterPathProxy(path));
      cities.add(
          _CityShape(path, Color(0xFF000000 | int.parse(fill, radix: 16))));
    }
    // Each path is one province. Its actual bounds determine west-to-east order.
    cities.sort((a, b) =>
        a.path.getBounds().center.dx.compareTo(b.path.getBounds().center.dx));
    if (!mounted) return;
    setState(() => _cities = cities);
    _controller.value = MediaQuery.disableAnimationsOf(context) ? 1 : 0;
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('BATIDAN DOĞUYA BİR KEŞİF',
            style: TextStyle(
                color: SplashColors.gold, fontSize: 11, letterSpacing: 2)),
        const SizedBox(height: 24),
        Semantics(
          image: true,
          label:
              'Türkiye haritası. 81 şehir batıdan doğuya tek tek farklı renklerle boyanır.',
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AspectRatio(
                  aspectRatio: 1024 / 500,
                  child: _cities == null
                      ? const SizedBox.expand()
                      : AnimatedBuilder(
                          animation: _controller,
                          builder: (_, __) => CustomPaint(
                            painter:
                                _ProvincePainter(_cities!, _controller.value),
                            child: const SizedBox.expand(),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        const ScenePanel(
            child: Column(children: [
          Text('81 şehir · 100 yumurtalık döngü',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: SplashColors.goldLight,
                  fontFamily: 'serif',
                  fontSize: 23)),
          SizedBox(height: 14),
          Text(
              'İlk 81 yumurtada Türkiye’nin 81 şehrinin konseptini keşfet. Bu yolculuk her 100 yumurtada yeniden başlar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.eggCream, height: 1.6)),
          SizedBox(height: 16),
          Icon(Icons.all_inclusive, color: SplashColors.goldLight, size: 34),
          SizedBox(height: 8),
          Text('Yeni döngü, daha değerli yumurtalar, daha zorlu sorular.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SplashColors.textMuted)),
        ])),
      ]);
}

final class _CityShape {
  const _CityShape(this.path, this.color);
  final Path path;
  final Color color;
}

final class _FlutterPathProxy extends PathProxy {
  _FlutterPathProxy(this.path);
  final Path path;
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void cubicTo(
          double x1, double y1, double x2, double y2, double x3, double y3) =>
      path.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void close() => path.close();
}

final class _ProvincePainter extends CustomPainter {
  const _ProvincePainter(this.cities, this.progress);
  final List<_CityShape> cities;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 1024;
    canvas.save();
    canvas.translate(0, (size.height - 500 * scale) / 2);
    canvas.scale(scale);
    final base = Paint()..color = const Color(0xFF70434A);
    for (final city in cities) {
      canvas.drawPath(city.path, base);
    }
    final revealed = (cities.length * progress).floor().clamp(0, cities.length);
    for (var i = 0; i < revealed; i++) {
      canvas.drawPath(cities[i].path, Paint()..color = cities[i].color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProvincePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.cities != cities;
}
