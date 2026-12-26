import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A labelled sub-figure under a hero amount (e.g. "Received" / "Costs").
class RqHeroSubValue {
  const RqHeroSubValue({required this.label, required this.value});

  final String label;
  final String value;
}

/// The gradient card that carries the screen's MAIN number — the one figure the
/// owner looks at first (cash left, outstanding, today's sales).
///
/// It paints the darkened [AppColors.heroCardGradient] so WHITE text clears
/// 4.5:1 over the whole gradient. The amount is forced LTR with tabular figures
/// and shrinks to fit rather than wrap or clip. [child] is an optional inline
/// visual (e.g. an [RqChart]); up to two [subValues] sit along the bottom.
class RqHeroCard extends StatelessWidget {
  const RqHeroCard({
    required this.label,
    required this.amount,
    this.child,
    this.subValues = const <RqHeroSubValue>[],
    this.onTap,
    super.key,
  });

  final String label;

  /// The main figure, already formatted by the backend/formatter. Never
  /// computed here.
  final String amount;

  final Widget? child;
  final List<RqHeroSubValue> subValues;
  final VoidCallback? onTap;

  static const Color _onGradient = Colors.white;
  static final Color _onGradientSoft = Colors.white.withValues(alpha: 0.82);

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: AppTextStyles.bodyStrong.copyWith(color: _onGradientSoft),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          // Money: forced LTR, tabular, one line, shrink-to-fit — never cut.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  amount,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.metricValue.copyWith(color: _onGradient),
                ),
              ),
            ),
          ),
          if (child != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            child!,
          ],
          if (subValues.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                for (int i = 0; i < subValues.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: _SubValue(
                      data: subValues[i],
                      soft: _onGradientSoft,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );

    const BoxDecoration decoration = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppColors.heroCardGradient,
      ),
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
    );

    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: content);
    }
    return Material(
      color: Colors.transparent,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.card)),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: decoration,
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class _SubValue extends StatelessWidget {
  const _SubValue({required this.data, required this.soft});

  final RqHeroSubValue data;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          data.label,
          style: AppTextStyles.caption.copyWith(color: soft),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                data.value,
                style: AppTextStyles.bodyStrong.copyWith(color: Colors.white),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A soft blue/green ambient light to sit behind the HOME header only — two
/// blurred radial tints, no stars and no grid. Place it as the bottom layer of
/// a Stack behind the greeting/app bar; it is purely decorative and ignores
/// pointers.
class RqHeaderGlow extends StatelessWidget {
  const RqHeaderGlow({this.height = 220, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -80,
              left: -40,
              child: _blob(AppColors.glowBlue.withValues(alpha: 0.22)),
            ),
            Positioned(
              top: -60,
              right: -50,
              child: _blob(AppColors.glowGreen.withValues(alpha: 0.18)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(Color color) {
    return Container(
      width: 240,
      height: 240,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
