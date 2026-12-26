import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/password_rules.dart';
import '../../../../l10n/app_localizations.dart';

/// Live password strength meter + rule checklist, mirroring the web app's
/// signup panel: a segmented strength bar over a two-column list where each
/// rule turns green (tick) once satisfied and shows a muted dot otherwise.
///
/// Stateless — the parent owns the password value and rebuilds this on every
/// keystroke via `onChanged`.
class PasswordRulesChecklist extends StatelessWidget {
  const PasswordRulesChecklist({required this.password, super.key});

  final String password;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int satisfied = PasswordRules.satisfiedCount(password);
    final int total = PasswordRules.all.length;
    final Color mutedColor = theme.textTheme.bodySmall?.color ?? theme.hintColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Segmented strength bar (one segment per rule).
        Row(
          children: List<Widget>.generate(total, (int i) {
            final bool filled = i < satisfied;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: filled ? _strengthColor(satisfied, total) : mutedColor.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        // Two-column rule list.
        LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) => Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: PasswordRules.all.map((PasswordRule rule) {
                    final bool ok = rule.test(password);
                    return SizedBox(
                      width: (box.maxWidth - 16) / 2,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            ok ? Icons.check_circle : Icons.circle_outlined,
                            size: 16,
                            color: ok ? AppColors.positive : mutedColor.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _text(AppLocalizations.of(context)!, rule),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: ok ? AppColors.positive.ink(context) : mutedColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                )),
      ],
    );
  }

  static String _text(AppLocalizations l, PasswordRule rule) =>
      <String>[l.pwLen, l.pwLower, l.pwUpper, l.pwDigit, l.pwSymbol][PasswordRules.all.indexOf(rule)];

  Color _strengthColor(int satisfied, int total) {
    if (satisfied <= 2) return AppColors.negative;
    if (satisfied < total) return AppColors.warning;
    return AppColors.positive;
  }
}
