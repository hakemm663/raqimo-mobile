import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// A FAB painted with the brand blue→emerald gradient (the same mix used on
/// the hero cards and nav container) instead of a flat colour. Use in place
/// of [FloatingActionButton] for the app's primary actions.
class GradientFab extends StatelessWidget {
  const GradientFab({
    required this.icon,
    required this.onPressed,
    this.heroTag,
    this.label,
    this.tooltip,
    super.key,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Object? heroTag;
  final String? label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget child = label == null
        ? Icon(icon, color: Colors.white)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(label!,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ],
          );

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
        borderRadius: BorderRadius.circular(label == null ? 18 : 28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(label == null ? 18 : 28),
          onTap: () {
            HapticFeedback.lightImpact();
            onPressed();
          },
          child: Padding(
            padding: label == null
                ? const EdgeInsets.all(16)
                : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }
}
