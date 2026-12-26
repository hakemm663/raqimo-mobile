import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'rq_field.dart';

/// A search input: a leading search glyph and a clear button that appears only
/// when there is text. The [controller] is owned by the caller. Copy ([hint])
/// is passed in.
class RqSearchField extends StatelessWidget {
  const RqSearchField({
    required this.controller,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return RqField(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.text,
      prefixIcon: Icons.search_rounded,
      suffix: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (BuildContext context, TextEditingValue value, _) {
          if (value.text.isEmpty) return const SizedBox.shrink();
          return IconButton(
            icon: Icon(Icons.close_rounded, size: 18, color: secondary),
            tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
            onPressed: () {
              controller.clear();
              onChanged?.call('');
              onClear?.call();
            },
          );
        },
      ),
    );
  }
}
