import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// The coloured container behind an icon in lists, tiles and cards. [color]
/// carries the meaning (blue money in, amber late or out, teal waiting, green
/// done). Shows an [icon], or up to two letters in [initials].
class RqIconTile extends StatelessWidget {
  const RqIconTile({
    required this.color,
    this.icon,
    this.initials,
    this.size = 40,
    super.key,
  }) : assert((icon == null) != (initials == null),
            'Give an icon or initials, not both');

  final Color color;
  final IconData? icon;
  final String? initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Darker ink on light backgrounds, lighter on dark: readable on its tint.
    final Color ink = isDark
        ? Color.lerp(color, Colors.white, 0.28)!
        : Color.lerp(color, Colors.black, 0.28)!;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              color.withValues(alpha: isDark ? 0.34 : 0.22),
              color.withValues(alpha: isDark ? 0.12 : 0.08),
            ],
          ),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        child: icon != null
            ? Icon(icon, size: size * 0.5, color: ink)
            : Text(
                initials!,
                textScaler: TextScaler.noScaling,
                style: AppTextStyles.bodyStrong
                    .copyWith(color: ink, fontSize: size * 0.34),
              ),
      ),
    );
  }
}
