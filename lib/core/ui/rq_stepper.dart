import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/money_formatter.dart';

/// A compact quantity stepper: −, a value, +. Bounded by [min]/[max] and
/// stepped by [step]; the buttons disable at the bounds. The value is shown with
/// tabular figures. State is owned by the caller — it reports changes via
/// [onChanged] and never mutates on its own.
class RqStepper extends StatelessWidget {
  const RqStepper({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.step = 1,
    this.decrementSemanticLabel,
    this.incrementSemanticLabel,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;
  final int step;
  final String? decrementSemanticLabel;
  final String? incrementSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool canDec = value - step >= min;
    final bool canInc = max == null || value + step <= max!;
    final Color fg =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            enabled: canDec,
            semanticLabel: decrementSemanticLabel,
            onTap: () => onChanged(value - step),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              localDigits('$value'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.money.copyWith(color: fg),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            enabled: canInc,
            semanticLabel: incrementSemanticLabel,
            onTap: () => onChanged(value + step),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.semanticLabel,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = enabled
        ? AppColors.brand
        : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextSecondary)
            .withValues(alpha: 0.5);
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: InkResponse(
        onTap: enabled ? onTap : null,
        radius: 28,
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(child: Icon(icon, size: 20, color: color)),
        ),
      ),
    );
  }
}
