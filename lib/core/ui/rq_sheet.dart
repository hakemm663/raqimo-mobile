import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A bottom sheet that follows the finger: dragged down it closes, on iPhone and
/// Android alike. (A Cupertino popup cannot be dragged at all.) Feature code
/// calls [RqSheet.show] and never touches `showModalBottomSheet`.
///
/// Content never hides under the home indicator / bottom bar — the body is
/// wrapped in a bottom [SafeArea] and padded for the keyboard inset.
abstract final class RqSheet {
  /// For sheets whose content is full-width rows.
  static const EdgeInsets listPadding = EdgeInsets.symmetric(vertical: AppSpacing.lg);

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? title,
    bool isScrollControlled = true,
    bool isDismissible = true,
    EdgeInsetsGeometry? contentPadding,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    Widget wrap(BuildContext ctx) => _RqSheetContainer(
          title: title,
          surface: surface,
          isDark: isDark,
          canPull: isDismissible,
          // Default suits forms. Sheets made of RqListRow, which carries its
          // own 16px, pass [listPadding] so rows line up with the title.
          contentPadding: contentPadding ?? const EdgeInsets.all(AppSpacing.lg),
          child: builder(ctx),
        );

    return showModalBottomSheet<T>(
      context: context,
      // Open above the bottom bar / tab shell, not inside a tab's navigator.
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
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
    required this.canPull,
    this.title,
  });

  final Widget child;
  final Color surface;
  final bool isDark;
  final EdgeInsetsGeometry contentPadding;
  final String? title;
  final bool canPull;

  @override
  Widget build(BuildContext context) {
    final Color secondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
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
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                // Scroll when the content is taller than the available height.
                Flexible(
                  child: _PullToClose(
                    enabled: canPull,
                    child: SingleChildScrollView(
                      padding: contentPadding,
                      child: child,
                    ),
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

/// Content taller than the sheet scrolls and keeps the drag for itself. Pulled
/// down while it stands at its top, it closes the sheet as well.
class _PullToClose extends StatefulWidget {
  const _PullToClose({required this.enabled, required this.child});
  final bool enabled;
  final Widget child;

  @override
  State<_PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<_PullToClose> {
  static const double _enough = 64;
  double _pulled = 0;
  bool _fromTop = false;
  bool _closing = false;

  bool _onScroll(ScrollNotification n) {
    // Not a list, a row of pictures or a long text field inside the content.
    if (n.depth != 0 || n.metrics.axis != Axis.vertical || _closing) return false;
    switch (n) {
      case ScrollStartNotification():
        _pulled = 0;
        // Scrolling back up fast must not throw the sheet away.
        _fromTop = n.metrics.pixels <= n.metrics.minScrollExtent;
      // Android stops at the top and reports what is too much.
      case OverscrollNotification(:final double overscroll, :final DragUpdateDetails? dragDetails):
        if (dragDetails != null && overscroll < 0) _pulled -= overscroll;
      // The iPhone goes past the top, and springs back when the finger lifts.
      case ScrollUpdateNotification(:final DragUpdateDetails? dragDetails):
        if (dragDetails != null) {
          _pulled = n.metrics.minScrollExtent - n.metrics.pixels;
        } else {
          _release();
        }
      case ScrollEndNotification():
        _release();
      default:
    }
    return false;
  }

  void _release() {
    final bool close = widget.enabled && _fromTop && _pulled > _enough;
    _pulled = 0;
    if (!close) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child);
}
