import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Raqimo AI orb — the same identity as the web chat: a glowing sphere with
/// a slowly turning blue → teal sweep. Respects reduce-motion.
class AiOrb extends StatefulWidget {
  const AiOrb({super.key, this.size = 30, this.floating = false});

  final double size;
  final bool floating;

  @override
  State<AiOrb> createState() => _AiOrbState();
}

class _AiOrbState extends State<AiOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double s = widget.size;
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? child) {
        final double t = _c.value;
        final double lift = widget.floating ? math.sin(t * 2 * math.pi * 2) * 4 : 0;
        return Transform.translate(
          offset: Offset(0, lift),
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: const <Color>[AppColors.brandBlue, AppColors.brandTeal, AppColors.brandBlue],
                transform: GradientRotation(t * 2 * math.pi),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                    color: AppColors.brandTeal.withValues(alpha: 0.55), blurRadius: s * 0.6, spreadRadius: -s * 0.1),
              ],
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.35, -0.45),
                  radius: 0.75,
                  colors: <Color>[Color(0x73FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
              child: Icon(Icons.auto_awesome, size: s * 0.46, color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}
