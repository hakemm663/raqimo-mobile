import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The app's single, branded toast. Replaces bare `SnackBar(content: Text(...))`
/// everywhere so every "pop note" shares one premium look (CLAUDE.md §2):
/// floating, rounded, a tinted status glyph, and a colored hairline that
/// signals success / error / info at a glance — in both themes.
enum _Kind { success, error, info }

abstract final class AppSnackbar {
  static void success(BuildContext context, String message) =>
      _show(context, message, _Kind.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, _Kind.error);

  static void info(BuildContext context, String message) =>
      _show(context, message, _Kind.info);

  static void _show(BuildContext context, String message, _Kind kind) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final (Color accent, IconData icon) = switch (kind) {
      _Kind.success => (AppColors.positive, Icons.check_circle_rounded),
      _Kind.error => (AppColors.negative, Icons.error_rounded),
      _Kind.info => (AppColors.brand, Icons.info_rounded),
    };

    final Color surface =
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface;

    // Float above the frosted nav pill when inside the shell.
    // Nav pill: 62 px height + 8 px bottom margin + device safe area.
    // On screens without the nav this still lands above the home indicator.
    final double snackBottom =
        MediaQuery.viewPaddingOf(context).bottom + 78;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: surface,
          elevation: 10,
          duration: const Duration(seconds: 3),
          margin: EdgeInsets.fromLTRB(16, 0, 16, snackBottom),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: accent.withValues(alpha: 0.45), width: 1),
          ),
          content: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
