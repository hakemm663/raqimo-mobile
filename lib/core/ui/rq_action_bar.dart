import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A sticky bottom action bar for a screen's primary action(s). It sits on a
/// surface with a hairline top border and a bottom [SafeArea], so it clears the
/// home indicator and the page content above is never hidden under it. Pass
/// ready-made buttons (e.g. [RqButton]); copy lives on them.
///
/// Place it in the Scaffold's `bottomNavigationBar` slot, or at the end of a
/// Column, so the scroll area is laid out above it.
class RqActionBar extends StatelessWidget {
  const RqActionBar({
    required this.primary,
    this.secondary,
    super.key,
  });

  final Widget primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: <Widget>[
              if (secondary != null) ...<Widget>[
                Expanded(child: secondary!),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(child: primary),
            ],
          ),
        ),
      ),
    );
  }
}
