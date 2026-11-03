import 'package:flutter/material.dart';

import 'splash_style.dart';

final class SplashError extends StatelessWidget {
  const SplashError({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SplashStyle.ink, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar dene'),
            style: FilledButton.styleFrom(
              backgroundColor: SplashStyle.accent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      );
}
