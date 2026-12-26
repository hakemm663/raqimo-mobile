import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_text_styles.dart';

/// The coloured container behind an icon in lists, tiles and cards. [color]
/// carries the meaning (blue money in, amber late or out, teal waiting, green
/// done). Shows an [icon], up to two letters in [initials], or the logo of another
/// app from an [svg] file, in its own colours.
class RqIconTile extends StatelessWidget {
  const RqIconTile({
    required this.color,
    this.icon,
    this.initials,
    this.svg,
    this.size = 40,
    super.key,
  }) : assert(
          (icon == null ? 0 : 1) + (initials == null ? 0 : 1) + (svg == null ? 0 : 1) == 1,
          'Give one of icon, initials, svg',
        );

  final Color color;
  final IconData? icon;
  final String? initials;
  final String? svg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Darker ink on light backgrounds, lighter on dark: readable on its tint.
    final Color ink = isDark ? Color.lerp(color, Colors.white, 0.28)! : Color.lerp(color, Colors.black, 0.28)!;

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
        child: switch ((icon, svg)) {
          (final IconData icon, _) => Icon(icon, size: size * 0.5, color: ink),
          (_, final String svg) => SvgPicture.asset(svg, width: size * 0.56, height: size * 0.56),
          _ => Text(
              initials!,
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.bodyStrong.copyWith(color: ink, fontSize: size * 0.34),
            ),
        },
      ),
    );
  }
}
