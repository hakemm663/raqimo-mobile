import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A controlled on-screen numeric keypad with a large amount display — for POS
/// / quick-amount entry. The [value] string is owned by the caller; each key
/// reports the new string through [onChanged] (append digit, one decimal point,
/// or backspace). It only edits the string — no money is computed here, and the
/// currency/format is the caller's. The grid keys are 48dp+ targets.
class RqKeypadField extends StatelessWidget {
  const RqKeypadField({
    required this.value,
    required this.onChanged,
    this.currency,
    this.allowDecimal = true,
    this.maxLength = 12,
    this.placeholder = '0',
    this.clearSemanticLabel,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? currency;
  final bool allowDecimal;
  final int maxLength;
  final String placeholder;
  final String? clearSemanticLabel;

  void _press(String key) {
    if (key == '.') {
      if (!allowDecimal || value.contains('.')) return;
      onChanged(value.isEmpty ? '0.' : '$value.');
    } else if (value.length < maxLength) {
      onChanged(value + key);
    }
  }

  void _backspace() {
    if (value.isNotEmpty) onChanged(value.substring(0, value.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Amount display — tabular, LTR, shrinks to fit.
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  value.isEmpty ? placeholder : value,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.displayLarge.copyWith(
                    color: value.isEmpty ? secondary : primary,
                  ),
                ),
                if (currency != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    currency!,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.title.copyWith(color: secondary),
                  ),
                ],
              ],
            ),
          ),
        ),
        for (final List<String> rowKeys in const <List<String>>[
          <String>['1', '2', '3'],
          <String>['4', '5', '6'],
          <String>['7', '8', '9'],
          <String>['.', '0', '<'],
        ])
          Row(
            children: <Widget>[
              for (final String k in rowKeys)
                Expanded(
                  child: _Key(
                    label: k,
                    primary: primary,
                    allowDecimal: allowDecimal,
                    clearSemanticLabel: clearSemanticLabel,
                    onTap: () => k == '<' ? _backspace() : _press(k),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.primary,
    required this.allowDecimal,
    required this.onTap,
    this.clearSemanticLabel,
  });

  final String label;
  final Color primary;
  final bool allowDecimal;
  final VoidCallback onTap;
  final String? clearSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isBackspace = label == '<';
    final bool isDecimal = label == '.';
    if (isDecimal && !allowDecimal) {
      return const SizedBox(height: 56);
    }
    return Semantics(
      button: true,
      label: isBackspace ? clearSemanticLabel : label,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: SizedBox(
          height: 56,
          child: Center(
            child: isBackspace
                ? Icon(Icons.backspace_outlined, size: 22, color: primary)
                : Text(
                    label,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.headline.copyWith(color: primary),
                  ),
          ),
        ),
      ),
    );
  }
}
