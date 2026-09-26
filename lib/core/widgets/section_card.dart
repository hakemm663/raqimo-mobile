import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A titled settings/form group used across Profile, Business profile and
/// Account (CLAUDE.md §2): a small tinted glyph + uppercase label above a
/// bordered card, so every settings surface reads as one system.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.children,
    this.icon,
    this.accent = AppColors.brand,
    this.childrenPadding = const EdgeInsets.fromLTRB(16, 16, 16, 4),
    super.key,
  });

  final String title;
  final List<Widget> children;
  final IconData? icon;
  final Color accent;
  final EdgeInsets childrenPadding;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 15, color: accent),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ),
        Card(
          child: Padding(
            padding: childrenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}
