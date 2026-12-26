import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/money_formatter.dart';
import 'rq_motion.dart';

enum RqChartKind { area, bar, line }

/// One set of values, one per point of the chart.
class RqChartSeries {
  const RqChartSeries(
      {required this.label, required this.values, this.kind = RqChartKind.bar, this.color, this.colors});
  final String label;
  final List<double> values;
  final RqChartKind kind;

  /// Null draws in the text colour, for a total over coloured bars.
  final Color? color;

  /// A colour for each bar, when every bar is another thing.
  final List<Color>? colors;
}

/// Areas, bars and a line over the same points. Touch or slide to read a point:
/// its values show in a box that always stays inside the chart. In Arabic time
/// runs from right to left, as on the website.
class RqChart extends StatefulWidget {
  const RqChart({
    required this.series,
    required this.labels,
    required this.format,
    required this.summary,
    this.titles,
    this.notes,
    this.height = 220,
    this.legend = true,
    super.key,
  });

  final List<RqChartSeries> series;

  /// Under the axis; those that do not fit are left out.
  final List<String> labels;

  /// The first line of the box, when it should say more than the label.
  final List<String>? titles;

  /// A last line in the box, for instance how many deals.
  final List<String>? notes;
  final String Function(double value) format;

  /// What a screen reader says about the chart.
  final String summary;
  final double height;
  final bool legend;

  @override
  State<RqChart> createState() => _RqChartState();
}

class _RqChartState extends State<RqChart> with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this, duration: RqMotion.chart);
  int? _at;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) _play();
    _started = true;
  }

  @override
  void didUpdateWidget(RqChart old) {
    super.didUpdateWidget(old);
    if (_same(old)) return;
    _at = null;
    _play();
  }

  bool _same(RqChart old) {
    if (old.series.length != widget.series.length || old.labels.length != widget.labels.length) return false;
    for (int s = 0; s < widget.series.length; s++) {
      final List<double> a = old.series[s].values, b = widget.series[s].values;
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
    }
    return true;
  }

  void _play() {
    if (RqMotion.enabled(context)) {
      _grow.forward(from: 0);
    } else {
      _grow.value = 1;
    }
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  void _show(int? i) {
    if (i == _at) return;
    if (i != null) HapticFeedback.selectionClick();
    setState(() => _at = i);
  }

  String _read(int i) => <String>[
        widget.titles?[i] ?? widget.labels[i],
        for (final RqChartSeries s in widget.series) '${s.label} ${widget.format(s.values[i])}',
        if (widget.notes != null) widget.notes![i],
      ].join(', ');

  @override
  Widget build(BuildContext context) {
    final int n = widget.labels.length;
    if (n == 0) return const SizedBox.shrink();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final TextStyle axis = AppTextStyles.caption
        .copyWith(fontSize: 11, color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final TextScaler scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final Color ink = dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final int? at = _at;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Semantics(
        label: widget.summary,
        value: _read(at ?? n - 1),
        increasedValue: _read(math.min((at ?? n - 2) + 1, n - 1)),
        decreasedValue: _read(math.max((at ?? n) - 1, 0)),
        onIncrease: () => _show(math.min((at ?? n - 2) + 1, n - 1)),
        onDecrease: () => _show(math.max((at ?? n) - 1, 0)),
        excludeSemantics: true,
        child: LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
          final _Plot plot = _Plot.of(widget, Size(box.maxWidth, widget.height), axis, scaler, rtl: rtl);
          return TapRegion(
            onTapOutside: (_) => _show(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (TapUpDetails d) {
                final int i = plot.nearest(d.localPosition.dx);
                _show(i == _at ? null : i);
              },
              onHorizontalDragStart: (DragStartDetails d) => _show(plot.nearest(d.localPosition.dx)),
              onHorizontalDragUpdate: (DragUpdateDetails d) => _show(plot.nearest(d.localPosition.dx)),
              child: SizedBox(
                height: widget.height,
                child: TweenAnimationBuilder<double>(
                  // The cursor glides from point to point.
                  tween: Tween<double>(end: (at ?? 0).toDouble()),
                  duration: RqMotion.of(context, at == null ? Duration.zero : RqMotion.fast),
                  curve: RqMotion.standard,
                  builder: (_, double cursor, __) => Stack(children: <Widget>[
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _ChartPainter(
                            chart: widget,
                            plot: plot,
                            grow: CurvedAnimation(parent: _grow, curve: RqMotion.standard),
                            cursor: at == null ? null : cursor,
                            picked: at,
                            ink: ink,
                            surface: dark ? AppColors.darkSurface : AppColors.lightSurface,
                            grid: dark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                      ),
                    ),
                    if (at != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomSingleChildLayout(
                            delegate: _BoxPlace(plot.x(cursor), plot.area),
                            child: _Readout(
                              title: widget.titles?[at] ?? widget.labels[at],
                              note: widget.notes?[at],
                              rows: <(Color, String, String)>[
                                for (final RqChartSeries s in widget.series)
                                  (s.colors?[at] ?? s.color ?? ink, s.label, widget.format(s.values[at])),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          );
        }),
      ),
      if (widget.legend) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        Wrap(spacing: AppSpacing.lg, runSpacing: AppSpacing.xs, children: <Widget>[
          for (final RqChartSeries s in widget.series)
            RqLegend(color: s.color ?? ink, label: s.label, line: s.kind == RqChartKind.line),
        ]),
      ],
    ]);
  }
}

/// A colour and what it stands for.
class RqLegend extends StatelessWidget {
  const RqLegend({required this.color, required this.label, this.line = false, super.key});
  final Color color;
  final String label;
  final bool line;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Container(
          width: line ? 14 : 10,
          height: line ? 2 : 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(line ? 1 : 3)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(label, style: AppTextStyles.caption)),
      ]);
}

/// Where everything goes: the axis numbers, the points and the bars.
class _Plot {
  _Plot._(this.area, this.low, this.high, this.ticks, this.labels, this.count,
      {required this.rtl, required this.banded});

  factory _Plot.of(RqChart c, Size size, TextStyle style, TextScaler scaler, {required bool rtl}) {
    double low = 0, high = 0;
    for (final RqChartSeries s in c.series) {
      for (final double v in s.values) {
        low = math.min(low, v);
        high = math.max(high, v);
      }
    }
    if (high == low) high = 1;
    final double step = _niceStep((high - low) / 4);
    low = (low / step).floorToDouble() * step;
    high = (high / step).ceilToDouble() * step;
    final bool banded = c.series.any((RqChartSeries s) => s.kind == RqChartKind.bar);
    TextPainter text(String t, {int lines = 1}) => TextPainter(
        textAlign: TextAlign.center,
        text: TextSpan(text: t, style: style),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        textScaler: scaler,
        maxLines: lines)
      ..layout();
    final List<(double, TextPainter)> ticks = <(double, TextPainter)>[
      for (int i = 0; i <= ((high - low) / step).round(); i++) (low + i * step, text(formatCompact(low + i * step))),
    ];
    final double side = ticks.fold(0.0, (double w, (double, TextPainter) t) => math.max(w, t.$2.width)) + AppSpacing.sm;
    final List<TextPainter> labels = <TextPainter>[
      // Two words go on two lines under a bar.
      for (final String t in c.labels)
        banded && c.labels.length <= 6 ? text(t.replaceFirst(' ', '\n'), lines: 2) : text(t),
    ];
    final double under = labels.fold(0.0, (double h, TextPainter t) => math.max(h, t.height)) + AppSpacing.sm;
    return _Plot._(
      Rect.fromLTRB(rtl ? 4 : side, ticks.first.$2.height / 2, size.width - (rtl ? side : 4), size.height - under),
      low,
      high,
      ticks,
      labels,
      c.labels.length,
      rtl: rtl,
      banded: banded,
    );
  }

  final Rect area;
  final double low, high;
  final List<(double, TextPainter)> ticks;
  final List<TextPainter> labels;
  final int count;
  final bool rtl, banded;

  double get band => area.width / count;

  /// Bars sit in the middle of their band; lines reach from edge to edge.
  double x(double i) {
    final double along = banded || count == 1 ? band * (i + 0.5) : area.width * i / (count - 1);
    return rtl ? area.right - along : area.left + along;
  }

  double y(double v) => area.bottom - (v - low) / (high - low) * area.height;

  int nearest(double dx) {
    final double along = rtl ? area.right - dx : dx - area.left;
    final double i = banded || count == 1 ? along / band - 0.5 : along / area.width * (count - 1);
    return i.round().clamp(0, count - 1);
  }

  static double _niceStep(double raw) {
    final double base = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final double m in const <double>[1, 2, 2.5, 5]) {
      if (raw <= base * m) return base * m;
    }
    return base * 10;
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.chart,
    required this.plot,
    required this.grow,
    required this.cursor,
    required this.picked,
    required this.ink,
    required this.surface,
    required this.grid,
  }) : super(repaint: grow);

  final RqChart chart;
  final _Plot plot;
  final Animation<double> grow;
  final double? cursor;
  final int? picked;
  final Color ink, surface, grid;

  double _y(double v) => plot.y(v * grow.value);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect a = plot.area;
    for (final (double v, TextPainter t) in plot.ticks) {
      final double y = plot.y(v);
      canvas.drawLine(Offset(a.left, y), Offset(a.right, y),
          Paint()..color = v == 0 ? grid.withValues(alpha: math.min(1, grid.a * 2.5)) : grid);
      t.paint(canvas, Offset(plot.rtl ? a.right + AppSpacing.sm : a.left - AppSpacing.sm - t.width, y - t.height / 2));
    }
    _labels(canvas, size);
    final double? c = cursor;
    if (c != null) {
      final double x = plot.x(c);
      if (plot.banded) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, a.center.dy), width: math.min(plot.band, 72), height: a.height),
              AppRadius.smR),
          Paint()..color = ink.withValues(alpha: 0.06),
        );
      } else {
        canvas.drawLine(Offset(x, a.top), Offset(x, a.bottom), Paint()..color = ink.withValues(alpha: 0.35));
      }
    }
    final List<RqChartSeries> bars = <RqChartSeries>[
      for (final RqChartSeries s in chart.series)
        if (s.kind == RqChartKind.bar) s
    ];
    for (int b = 0; b < bars.length; b++) {
      _bars(canvas, bars[b], b, bars.length);
    }
    for (final RqChartSeries s in chart.series) {
      if (s.kind == RqChartKind.area) _area(canvas, s);
      if (s.kind == RqChartKind.line) _line(canvas, s);
    }
    if (c == null || picked == null) return;
    for (final RqChartSeries s in chart.series) {
      if (s.kind == RqChartKind.bar) continue;
      final int i = c.floor(), j = math.min(i + 1, s.values.length - 1);
      final double v = s.values[i] + (s.values[j] - s.values[i]) * (c - i);
      final Offset o = Offset(plot.x(c), _y(v));
      canvas
        ..drawCircle(o, 6, Paint()..color = surface)
        ..drawCircle(o, 4, Paint()..color = s.color ?? ink);
    }
  }

  /// A few bars each keep their name, all made smaller when one is wider
  /// than the bar's place. Otherwise first and last, and as many between as fit.
  void _labels(Canvas canvas, Size size) {
    if (plot.banded && plot.count <= 6) {
      // One size for all of them.
      final double fit = plot.labels.fold(1.0, (double f, TextPainter t) => math.min(f, (plot.band - 4) / t.width));
      for (int i = 0; i < plot.count; i++) {
        final TextPainter t = plot.labels[i];
        canvas
          ..save()
          ..translate(plot.x(i.toDouble()) - t.width * fit / 2, plot.area.bottom + AppSpacing.sm)
          ..scale(fit);
        t.paint(canvas, Offset.zero);
        canvas.restore();
      }
      return;
    }
    final double widest = plot.labels.fold(0.0, (double w, TextPainter t) => math.max(w, t.width));
    final double each = plot.count == 1 ? 1 : (plot.x(1) - plot.x(0)).abs();
    final int every = math.max(1, ((widest + AppSpacing.md) / each).ceil());
    final int last = plot.count - 1;
    for (int i = 0; i <= last; i++) {
      if (i != last && (i % every != 0 || last - i < every)) continue;
      final TextPainter t = plot.labels[i];
      final double x = (plot.x(i.toDouble()) - t.width / 2).clamp(0.0, math.max(0.0, size.width - t.width));
      t.paint(canvas, Offset(x, plot.area.bottom + AppSpacing.sm));
    }
  }

  void _bars(Canvas canvas, RqChartSeries s, int nth, int of) {
    final double room = math.min(plot.band * 0.72, 28.0 * of + 3.0 * (of - 1));
    final double w = (room - 3.0 * (of - 1)) / of;
    for (int i = 0; i < s.values.length; i++) {
      final double v = s.values[i];
      if (v == 0) continue;
      final int slot = plot.rtl ? of - 1 - nth : nth;
      final double left = plot.x(i.toDouble()) - room / 2 + slot * (w + 3);
      final double zero = plot.y(0), y = _y(v);
      final Color c = s.colors?[i] ?? s.color ?? ink;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, math.min(y, zero), left + w, math.max(y, zero)),
          topLeft: Radius.circular(v > 0 ? math.min(5, w / 2) : 0),
          topRight: Radius.circular(v > 0 ? math.min(5, w / 2) : 0),
          bottomLeft: Radius.circular(v < 0 ? math.min(5, w / 2) : 0),
          bottomRight: Radius.circular(v < 0 ? math.min(5, w / 2) : 0),
        ),
        Paint()..color = c.withValues(alpha: picked == null || picked == i ? 1 : 0.4),
      );
    }
  }

  /// Totals change on the day itself, so they climb in steps.
  void _area(Canvas canvas, RqChartSeries s) {
    if (s.values.isEmpty) return;
    final Color c = s.color ?? ink;
    final Path line = Path()..moveTo(plot.x(0), _y(s.values.first));
    for (int i = 1; i < s.values.length; i++) {
      line
        ..lineTo(plot.x(i.toDouble()), _y(s.values[i - 1]))
        ..lineTo(plot.x(i.toDouble()), _y(s.values[i]));
    }
    final double zero = plot.y(0);
    final Path fill = Path.from(line)
      ..lineTo(plot.x(s.values.length - 1.0), zero)
      ..lineTo(plot.x(0), zero)
      ..close();
    canvas
      ..drawPath(
          fill,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[c.withValues(alpha: 0.32), c.withValues(alpha: 0.02)],
            ).createShader(plot.area))
      ..drawPath(line, _stroke(c));
  }

  void _line(Canvas canvas, RqChartSeries s) {
    if (s.values.isEmpty) return;
    final Offset first = Offset(plot.x(0), _y(s.values.first));
    if (s.values.length == 1) {
      canvas.drawCircle(first, 4, Paint()..color = s.color ?? ink);
      return;
    }
    final Path p = Path()..moveTo(first.dx, first.dy);
    Offset from = first;
    for (int i = 1; i < s.values.length; i++) {
      final Offset to = Offset(plot.x(i.toDouble()), _y(s.values[i]));
      final double mid = (from.dx + to.dx) / 2;
      p.cubicTo(mid, from.dy, mid, to.dy, to.dx, to.dy);
      from = to;
    }
    canvas.drawPath(p, _stroke(s.color ?? ink));
  }

  Paint _stroke(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.chart != chart ||
      old.cursor != cursor ||
      old.picked != picked ||
      old.ink != ink ||
      old.plot.area != plot.area;
}

/// Beside the touched point, on the side with room, never outside the chart.
class _BoxPlace extends SingleChildLayoutDelegate {
  const _BoxPlace(this.x, this.area);
  final double x;
  final Rect area;
  static const double _gap = 14;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints.loose(c.biggest);

  @override
  Offset getPositionForChild(Size size, Size child) {
    // Time grows towards one side, so the emptier half is the other one.
    final double left = x > area.center.dx ? x - _gap - child.width : x + _gap;
    return Offset(left.clamp(0.0, math.max(0.0, size.width - child.width)), 0);
  }

  @override
  bool shouldRelayout(_BoxPlace old) => old.x != x || old.area != area;
}

class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows, this.note});
  final String title;
  final List<(Color, String, String)> rows;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextStyle soft = AppTextStyles.caption
        .copyWith(fontSize: 12, color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final TextStyle strong = soft.copyWith(
        fontWeight: FontWeight.w700, color: dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: dark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.5 : 0.12), blurRadius: 16, offset: const Offset(0, 6))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: IntrinsicWidth(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(title, style: strong),
                  for (final (Color c, String label, String value) in rows)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Row(children: <Widget>[
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(label, style: soft)),
                        const SizedBox(width: AppSpacing.md),
                        Text(value, style: strong),
                      ]),
                    ),
                  if (note case final String t)
                    Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: Text(t, style: soft)),
                ]),
          ),
        ),
      ),
    );
  }
}
