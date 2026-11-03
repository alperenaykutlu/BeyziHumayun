import 'package:flutter/material.dart';

final class PalaceBackground extends StatelessWidget {
  const PalaceBackground({super.key});
  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: SizedBox.expand(
          child: Image.asset('eggs/bg.png',
              fit: BoxFit.cover, filterQuality: FilterQuality.medium),
        ),
      );
}
