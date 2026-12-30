import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';

/// A number for a thumb: large minus and plus, and the number itself can be typed.
class CountField extends StatelessWidget {
  const CountField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.max,
    this.enabled = true,
    super.key,
  });
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final double? max;
  final bool enabled;

  static String write(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

  void _step(int by) {
    double v = (numberOf(controller) ?? 0) + by;
    if (max != null && v > max!) v = max!;
    if (v < 0) v = 0;
    controller.text = write(v);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double now = numberOf(controller) ?? 0;
    Widget button(IconData icon, String tip, int by, bool on) => IconButton.filledTonal(
          tooltip: '$label: $tip',
          constraints: const BoxConstraints.tightFor(width: 56, height: 56),
          onPressed: enabled && on ? () => _step(by) : null,
          icon: Icon(icon),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      ExcludeSemantics(child: Text(label, style: AppTextStyles.caption)),
      const SizedBox(height: AppSpacing.xs),
      Row(children: <Widget>[
        button(Icons.remove_rounded, l.rcvLess, -1, now > 0),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Semantics(
            label: label,
            child: RqField(
              controller: controller,
              enabled: enabled,
              style: AppTextStyles.title,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: numberInput(decimals: 3),
              onChanged: (_) => onChanged(),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        button(Icons.add_rounded, l.rcvMore, 1, max == null || now < max!),
      ]),
    ]);
  }
}
