import 'package:flutter/material.dart';

import 'splash_style.dart';

final class SplashStatusText extends StatelessWidget {
  const SplashStatusText({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : SplashStyle.statusTransition,
        child: Text(
          message,
          key: ValueKey(message),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: SplashStyle.muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
