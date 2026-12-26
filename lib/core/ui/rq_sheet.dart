import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A bottom sheet with native behaviour chosen inside the design system:
/// Cupertino modal popup on iOS, Material modal bottom sheet elsewhere. Feature
/// code calls [RqSheet.show] and never touches `showModalBottomSheet`.
///
/// Content never hides under the home indicator / bottom bar — the body is
/// wrapped in a bottom [SafeArea] and padded for the keyboard inset.
abstract final class RqSheet {
  /// For sheets whose content is full-width rows.
  static const EdgeInsets listPadding =
      EdgeInsets.symmetric(vertical: AppSpacing.lg);

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? title,
    bool isScrollControlled = true,
    bool isDismissible = true,
    EdgeInsetsGeometry? contentPadding,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final bool cupertino = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    Widget wrap(BuildContext ctx) => _RqSheetContainer(
          title: title,
          surface: surface,
          isDark: isDark,
          // Default suits forms. Sheets made of RqListRow, which carries its
          // own 16px, pass [listPadding] so rows line up with the title.
          contentPadding: contentPadding ?? const EdgeInsets.all(AppSpacing.lg),
          child: builder(ctx),
        );

    if (cupertino) {
      return showCupertinoModalPopup<T>(
        context: context,
        // Open above the bottom bar / tab shell, not inside a tab's navigator.
        useRootNavigator: true,
        barrierDismissible: isDismissible,
        builder: wrap,
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      builder: wrap,
    );
  }
}

class _RqSheetContainer extends StatelessWidget {
  const _RqSheetContainer({
    required this.child,
    required this.surface,
    required this.isDark,
    required this.contentPadding,
    this.title,
  });

  final Widget child;
  final Color surface;
  final bool isDark;
  final EdgeInsetsGeometry contentPadding;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    // A Cupertino popup has no Material above it: without one, text gets the
    // yellow debug underline and rows have no ink.
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: AppRadius.sheetR),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: secondary.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                ),
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Text(
                      title!,
                      style: AppTextStyles.title.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                // Scroll when the content is taller than the available height.
                Flexible(
                  child: SingleChildScrollView(
                    padding: contentPadding,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
