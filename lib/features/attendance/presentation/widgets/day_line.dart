import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/attendance_day.dart';

/// The working day as one line: brand colour at work, striped amber on a break.
class DayLine extends StatelessWidget {
  const DayLine({required this.parts, super.key});
  final List<DayPart> parts;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 12,
            width: double.infinity,
            child: CustomPaint(painter: _DayLinePainter(parts, Directionality.of(context))),
          ),
        ),
      );
}

class _DayLinePainter extends CustomPainter {
  const _DayLinePainter(this.parts, this.direction);
  final List<DayPart> parts;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final int total = parts.fold(0, (int s, DayPart p) => s + p.length.inSeconds);
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final Rect all = Offset.zero & size;
    canvas.drawRect(all, Paint()..color = AppColors.brandBlue.withValues(alpha: .15));
    if (total == 0) return;
    final Paint work = Paint()
      ..shader = const LinearGradient(colors: <Color>[AppColors.brandBlue, AppColors.brandTeal, AppColors.positive])
          .createShader(all);
    final Paint stripe = Paint()
      ..color = Colors.black.withValues(alpha: .22)
      ..strokeWidth = 3;
    double x = 0;
    for (final DayPart p in parts) {
      final Rect r = Rect.fromLTWH(x, 0, size.width * p.length.inSeconds / total, size.height);
      canvas.drawRect(r, p.onBreak ? (Paint()..color = AppColors.warning) : work);
      if (p.onBreak) {
        canvas
          ..save()
          ..clipRect(r);
        for (double s = r.left - size.height; s < r.right; s += 8) {
          canvas.drawLine(Offset(s, size.height), Offset(s + size.height, 0), stripe);
        }
        canvas.restore();
      }
      x = r.right;
    }
  }

  @override
  bool shouldRepaint(_DayLinePainter old) => old.parts != parts || old.direction != direction;
}
