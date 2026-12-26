import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A circular avatar. Shows [image] when given, otherwise initials derived from
/// [name] (or an explicit [initials] override). The background tint is derived
/// deterministically from the name so the same person keeps the same colour.
class RqAvatar extends StatelessWidget {
  const RqAvatar({
    this.name,
    this.initials,
    this.image,
    this.size = 40,
    this.backgroundColor,
    super.key,
  });

  final String? name;
  final String? initials;
  final ImageProvider? image;
  final double size;
  final Color? backgroundColor;

  String get _initials => initials != null && initials!.isNotEmpty ? initials! : initialsOf(name);

  @override
  Widget build(BuildContext context) {
    final Color bg = backgroundColor ??
        AppColors.chartPalette[(name ?? '').hashCode.abs() %
            AppColors.chartPalette.length]
            .withValues(alpha: 0.22);
    final Color fg = backgroundColor != null
        ? (ThemeData.estimateBrightnessForColor(backgroundColor!) ==
                Brightness.dark
            ? Colors.white
            : AppColors.lightTextPrimary)
        : AppColors.brand;

    final Widget letters = Text(
                _initials,
                textDirection: TextDirection.ltr,
                // The circle does not grow, so its letters must not either.
                textScaler: TextScaler.noScaling,
                maxLines: 1,
                style: AppTextStyles.bodyStrong.copyWith(
                  color: fg,
                  fontSize: size * 0.38,
                ),
              );

    return Semantics(
      label: name,
      image: image != null,
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: image != null
            ? Image(
                image: image!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                excludeFromSemantics: true,
                frameBuilder: (_, Widget photo, int? frame, bool sync) => frame == null && !sync ? letters : photo,
                // A photo link that ran out shows the letters again.
                errorBuilder: (_, __, ___) => letters)
            : letters,
      ),
    );
  }
}

/// Up to two letters that stand for [name].
String initialsOf(String? name) {
  // Letters and digits only: "@_lanc.ko" is LK, not @_.
  final String n = (name ?? '').replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ').trim();
  if (n.isEmpty) return '?';
  final List<String> parts = n.split(' ');
  if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}
