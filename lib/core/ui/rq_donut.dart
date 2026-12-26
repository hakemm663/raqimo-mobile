import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/money_formatter.dart';
import 'rq_motion.dart';

typedef RqShare = ({String label, double value, Color color});

/// Shares of a whole: a ring with its list. Touch a part or its row and the
/// middle shows that part; otherwise it shows the total.
class RqDonut extends StatefulWidget {
  const RqDonut({required this.shares, required this.format, required this.totalLabel, super.key});
  final List<RqShare> shares;
  final String Function(double value) format;
  final String totalLabel;

  @override
  State<RqDonut> createState() => _RqDonutState();
}

class _RqDonutState extends State<RqDonut> {
  static const double _size = 156;
  static const double _ring = 24;
  int? _at;

  double get _total => widget.shares.fold(0, (double t, RqShare s) => t + s.value);

  @override
  void didUpdateWidget(RqDonut old) {
    super.didUpdateWidget(old);
    if ((_at ?? 0) >= widget.shares.length) _at = null;
  }

  void _pick(int i) {
    HapticFeedback.selectionClick();
    setState(() => _at = _at == i ? null : i);
  }

  void _touch(Offset o) {
    final Offset d = o - const Offset(_size / 2, _size / 2);
    if (d.distance > _size / 2 + 8 || d.distance < _size / 2 - _ring - 12) return;
    final double turn = ((math.atan2(d.dy, d.dx) + math.pi / 2) % (2 * math.pi)) / (2 * math.pi) * _total;
    double end = 0;
    for (int i = 0; i < widget.shares.length; i++) {
      end += widget.shares[i].value;
      if (turn <= end) return _pick(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double total = _total;
    if (total <= 0) return const SizedBox.shrink();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextStyle soft =
        AppTextStyles.caption.copyWith(color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final int? at = _at;
    final Widget ring = ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (TapUpDetails d) => _touch(d.localPosition),
        child: SizedBox.square(
          dimension: _size,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<String>(widget.shares.map((RqShare s) => s.value).join(',')),
            tween: Tween<double>(begin: 0, end: 1),
            duration: RqMotion.of(context, RqMotion.chart),
            curve: RqMotion.standard,
            builder: (_, double t, Widget? middle) =>
                CustomPaint(painter: _RingPainter(widget.shares, total, t, at), child: middle),
            child: Padding(
              padding: const EdgeInsets.all(_ring + AppSpacing.sm),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Text(at == null ? widget.totalLabel : widget.shares[at].label, style: soft),
                  Text(widget.format(at == null ? total : widget.shares[at].value), style: AppTextStyles.bodyStrong),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
    final Widget list = Column(children: <Widget>[
      for (int i = 0; i < widget.shares.length; i++)
        Semantics(
          button: true,
          selected: at == i,
          child: InkWell(
            onTap: () => _pick(i),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
              child: Row(children: <Widget>[
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: widget.shares[i].color, shape: BoxShape.circle)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(widget.shares[i].label,
                      style: at == i ? AppTextStyles.bodyStrong : AppTextStyles.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(widget.format(widget.shares[i].value), style: AppTextStyles.bodyStrong),
                const SizedBox(width: AppSpacing.sm),
                Text(formatPercent((widget.shares[i].value / total * 100).round()), style: soft),
              ]),
            ),
          ),
        ),
    ]);
    return LayoutBuilder(
      builder: (_, BoxConstraints box) => box.maxWidth >= 480
          ? Row(children: <Widget>[ring, const SizedBox(width: AppSpacing.xl), Expanded(child: list)])
          : Column(children: <Widget>[ring, const SizedBox(height: AppSpacing.md), list]),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.shares, this.total, this.t, this.picked);
  final List<RqShare> shares;
  final double total, t;
  final int? picked;

  @override
  void paint(Canvas canvas, Size size) {
    const double ring = _RqDonutState._ring;
    final Rect r = (Offset.zero & size).deflate(ring / 2 + 3);
    final double gap = shares.length > 1 ? 0.03 : 0;
    double from = -math.pi / 2;
    for (int i = 0; i < shares.length; i++) {
      final double sweep = shares[i].value / total * 2 * math.pi * t;
      canvas.drawArc(
        r,
        from + gap / 2,
        math.max(0.01, sweep - gap),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = picked == i ? ring + 6 : ring
          ..color = shares[i].color.withValues(alpha: picked == null || picked == i ? 1 : 0.4),
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.picked != picked || old.shares != shares;
}
