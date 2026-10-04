import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum _Variant { filled, tonal, outline }

/// Brand-consistent button with three visual variants.
///
/// - [RaqimoButton.filled]  — gradient CTA (blue→teal→emerald), glow,
///   heavy haptic. Use for the single primary action on a screen.
/// - [RaqimoButton.tonal]   — brand-tinted surface (no gradient), light
///   haptic. Use for secondary / supporting actions.
/// - [RaqimoButton.outline] — transparent body, brand-color border + label,
///   light haptic. Use for ghost / destructive-safe alternatives.
///
/// All variants:
/// - Dim to 55 % opacity when [onPressed] is null or [loading] is true.
/// - Respect the ambient [TextDirection] for icon placement.
/// - Show a circular progress indicator when [loading] is true.
/// - Have a minimum tap target height of 54 px (full-width by default).
class RaqimoButton extends StatelessWidget {
  // ── filled ───────────────────────────────────────────────────────────
  const RaqimoButton.filled({
    required this.onPressed,
    required this.label,
    this.loading = false,
    this.icon,
    super.key,
  }) : _variant = _Variant.filled;

  // ── tonal ────────────────────────────────────────────────────────────
  const RaqimoButton.tonal({
    required this.onPressed,
    required this.label,
    this.loading = false,
    this.icon,
    super.key,
  }) : _variant = _Variant.tonal;

  // ── outline ──────────────────────────────────────────────────────────
  const RaqimoButton.outline({
    required this.onPressed,
    required this.label,
    this.loading = false,
    this.icon,
    super.key,
  }) : _variant = _Variant.outline;

  final VoidCallback? onPressed;
  final String label;
  final bool loading;

  /// Optional leading icon. Respects ambient [TextDirection].
  final Widget? icon;

  final _Variant _variant;

  bool get _enabled => onPressed != null && !loading;

  void _handleTap() {
    if (!_enabled) return;
    if (_variant == _Variant.filled) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      label: label,
      child: Opacity(
        opacity: _enabled ? 1.0 : 0.55,
        child: switch (_variant) {
          _Variant.filled => _FilledBody(
              enabled: _enabled,
              onTap: _handleTap,
              loading: loading,
              label: label,
              icon: icon,
            ),
          _Variant.tonal => _TonalBody(
              enabled: _enabled,
              onTap: _handleTap,
              loading: loading,
              label: label,
              icon: icon,
            ),
          _Variant.outline => _OutlineBody(
              enabled: _enabled,
              onTap: _handleTap,
              loading: loading,
              label: label,
              icon: icon,
            ),
        },
      ),
    );
  }
}

// ── Shared children builder ──────────────────────────────────────────────────

Widget _buildContent({
  required BuildContext context,
  required String label,
  required bool loading,
  required Widget? icon,
  required Color textColor,
}) {
  if (loading) {
    return SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(textColor),
      ),
    );
  }
  if (icon != null) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        icon,
        const SizedBox(width: 8),
        Text(label,
            style: AppTextStyles.bodyStrong.copyWith(color: textColor)),
      ],
    );
  }
  return Text(label,
      style: AppTextStyles.bodyStrong.copyWith(color: textColor));
}

// ── Filled (gradient) ────────────────────────────────────────────────────────

class _FilledBody extends StatelessWidget {
  const _FilledBody({
    required this.enabled,
    required this.onTap,
    required this.loading,
    required this.label,
    this.icon,
  });

  final bool enabled;
  final VoidCallback onTap;
  final bool loading;
  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.heroGradient,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: enabled
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.brandBlue.withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            height: 54,
            child: Center(
              child: _buildContent(
                context: context,
                label: label,
                loading: loading,
                icon: icon,
                textColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Tonal (brand-tinted) ─────────────────────────────────────────────────────

class _TonalBody extends StatelessWidget {
  const _TonalBody({
    required this.enabled,
    required this.onTap,
    required this.loading,
    required this.label,
    this.icon,
  });

  final bool enabled;
  final VoidCallback onTap;
  final bool loading;
  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final bool dark =
        Theme.of(context).brightness == Brightness.dark;
    final Color bg = dark
        ? AppColors.brandBlue.withValues(alpha: 0.18)
        : AppColors.brandBlue.withValues(alpha: 0.10);
    const Color fg = AppColors.brandBlue;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            height: 54,
            child: Center(
              child: _buildContent(
                context: context,
                label: label,
                loading: loading,
                icon: icon,
                textColor: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Outline ──────────────────────────────────────────────────────────────────

class _OutlineBody extends StatelessWidget {
  const _OutlineBody({
    required this.enabled,
    required this.onTap,
    required this.loading,
    required this.label,
    this.icon,
  });

  final bool enabled;
  final VoidCallback onTap;
  final bool loading;
  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    const Color fg = AppColors.brandBlue;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.brandBlue.withValues(alpha: 0.60),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            height: 54,
            child: Center(
              child: _buildContent(
                context: context,
                label: label,
                loading: loading,
                icon: icon,
                textColor: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
