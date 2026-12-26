import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A confirm/cancel dialog with native presentation chosen inside here:
/// Cupertino alert on iOS, Material 3 dialog on Android. Returns `true` when the
/// confirm action is chosen, `false`/`null` otherwise. Feature code calls
/// [RqDialog.confirm] and never touches `showDialog` directly.
///
/// All copy is passed in. [destructive] styles the confirm action as a danger.
abstract final class RqDialog {
  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    required String confirmLabel,
    String? message,
    String? cancelLabel,
    bool destructive = false,
  }) {
    final bool cupertino = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (cupertino) {
      return showCupertinoDialog<bool>(
        context: context,
        builder: (BuildContext ctx) => CupertinoAlertDialog(
          title: Text(title),
          content: message == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(message),
                ),
          actions: <Widget>[
            if (cancelLabel != null)
              CupertinoDialogAction(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(cancelLabel),
              ),
            CupertinoDialogAction(
              isDestructiveAction: destructive,
              isDefaultAction: !destructive,
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
    }

    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        title: Text(title, style: AppTextStyles.title.copyWith(color: fg)),
        content: message == null ? null : Text(message),
        actions: <Widget>[
          if (cancelLabel != null)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(cancelLabel),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor:
                  destructive ? AppColors.negative : AppColors.brand,
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}
