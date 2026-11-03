import 'package:flutter/material.dart';

import '../../../../core/theme/splash_colors.dart';

final class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF641B2A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: SplashColors.gold.withValues(alpha: .35)),
        ),
        child: child,
      );
}

final class SettingsEntry extends StatelessWidget {
  const SettingsEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: SplashColors.gold.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: SplashColors.goldLight, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: SplashColors.eggCream,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(
                            color: SplashColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  const Icon(Icons.chevron_right,
                      color: SplashColors.goldLight),
            ]),
          ),
        ),
      );
}

final class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
        value: value,
        onChanged: onChanged,
        activeThumbColor: SplashColors.goldLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
        secondary: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: SplashColors.gold.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: SplashColors.goldLight, size: 22),
        ),
        title: Text(title,
            style: const TextStyle(
                color: SplashColors.eggCream,
                fontWeight: FontWeight.w700,
                fontSize: 15)),
        subtitle: Text(subtitle,
            style:
                const TextStyle(color: SplashColors.textMuted, fontSize: 12)),
      );
}

final class SettingsNote extends StatelessWidget {
  const SettingsNote(
      {required this.text, this.icon = Icons.info_outline, super.key});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SettingsCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: SplashColors.goldLight, size: 22),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: SplashColors.eggCream, height: 1.5))),
        ]),
      );
}
