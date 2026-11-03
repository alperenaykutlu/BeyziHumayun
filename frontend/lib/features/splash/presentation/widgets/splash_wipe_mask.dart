import 'package:flutter/material.dart';
import '../../../../core/constants/splash_durations.dart';

final class SplashWipeMask extends StatelessWidget {
  const SplashWipeMask(
      {required this.progress, required this.child, super.key});
  final Animation<double> progress;
  final Widget child;
  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: SnakeWipeClipper(progress),
        child: child,
      );
}

final class SnakeWipeClipper extends CustomClipper<Path> {
  SnakeWipeClipper(this.progress) : super(reclip: progress);
  final Animation<double> progress;
  @override
  Path getClip(Size size) {
    final path = Path();
    const count = SplashConstants.wipeBandCount;
    final height = size.height / count;
    for (var band = 0; band < count; band++) {
      final erased = (progress.value * count - band).clamp(0.0, 1.0);
      if (erased >= 1) continue;
      path.addRect(Rect.fromLTRB(
        band.isEven ? size.width * erased : 0,
        band * height,
        band.isEven ? size.width : size.width * (1 - erased),
        (band + 1) * height,
      ));
    }
    return path;
  }

  @override
  bool shouldReclip(covariant SnakeWipeClipper oldClipper) =>
      oldClipper.progress != progress;
}
