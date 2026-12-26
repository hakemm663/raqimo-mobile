import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/number_input.dart';
import 'rq_field.dart';

/// A money input. Numeric keyboard, tabular figures, forced LTR (so the amount
/// reads correctly in Arabic), with the currency shown as a non-wrapping suffix.
/// The backend remains the source of truth for any computed total — this only
/// captures what the user types.
class RqMoneyField extends StatelessWidget {
  const RqMoneyField({
    required this.controller,
    required this.currency,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.onChanged,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;

  /// Currency code shown as the suffix, e.g. "EGP" — caller-supplied copy.
  final String currency;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return RqField(
      controller: controller,
      focusNode: focusNode,
      label: label,
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onChanged: onChanged,
      textDirection: TextDirection.ltr,
      style: AppTextStyles.money,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: numberInput(),
      suffix: Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            currency,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.money.copyWith(color: secondary),
          ),
        ),
      ),
    );
  }
}
