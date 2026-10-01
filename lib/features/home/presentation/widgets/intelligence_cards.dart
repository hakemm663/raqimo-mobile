import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/animated_count_text.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../../domain/entities/smart_tip.dart';
import 'home_motion.dart';

/// Raqimo Intelligence cards for the Home screen.
///
/// All PURE presentational widgets: they take already-resolved domain data
/// plus display options and hold no business logic or data access. Loading /
/// empty / error are handled one level up by `HomeSectionView`.
///
/// Voice: these speak like a helpful friend, not an accountant. Labels lead
/// with meaning ("You'll get paid…") over jargon ("receivables aging").
/// Arabic equivalents are chosen to be equally plain-spoken.

// ─────────────────────────────────────────────────────────────────────────
// Account readiness — animated brand ring
// ─────────────────────────────────────────────────────────────────────────

/// "Your account is 88% ready — 7 of 8 done". [percent] is 0–100, already
/// derived from the real business profile. The ring fills on a blue→green
/// brand sweep and animates up to [percent]; progress feels rewarding, which
/// is the point — it's a reason to come back and finish setup.
class AccountReadinessCard extends StatelessWidget {
  const AccountReadinessCard({
    required this.percent,
    required this.completed,
    required this.total,
    this.nextStepLabel,
    this.onTapMissingField,
    super.key,
  });

  final double percent;
  final int completed;
  final int total;
  final String? nextStepLabel;

  /// Tapping the card (or its next-step chip) fires this — the app wires it to
  /// open the business-profile edit screen where the missing field is filled.
  final VoidCallback? onTapMissingField;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final double fraction = (percent / 100).clamp(0.0, 1.0);
    final bool done = nextStepLabel == null;

    // One spoken sentence for the ring + text block; the animating percentage
    // inside the ring is excluded so it isn't announced digit-by-digit.
    final String readyLine = done
        ? (ar ? 'كل حاجة جاهزة' : "You're all set up")
        : (ar
            ? 'إنت جاهز ${percent.round()}%'
            : "You're ${percent.round()}% set up");
    final String progressLine =
        ar ? '$completed من $total خلصت' : '$completed of $total done';
    final String nextLine = nextStepLabel == null
        ? ''
        : (ar ? '، التالي: $nextStepLabel' : ', next: $nextStepLabel');
    final String semanticLabel = '$readyLine, $progressLine$nextLine';

    return Semantics(
      container: true,
      label: semanticLabel,
      button: onTapMissingField != null,
      excludeSemantics: true,
      child: Card(
      child: InkWell(
      onTap: onTapMissingField,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            // The ring repaints every frame while it fills; isolate it so it
            // never invalidates the sibling text column.
            RepaintBoundary(
              child: SizedBox(
                width: 60,
                height: 60,
                child: AnimatedFraction(
                  value: fraction,
                  builder: (BuildContext context, double v) {
                    return CustomPaint(
                      painter: _ReadinessRingPainter(
                        fraction: v,
                        track: Theme.of(context).dividerColor,
                      ),
                      child: Center(
                        child: Text(
                          '${(v * 100).round()}%',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    done
                        ? (ar ? 'كل حاجة جاهزة' : "You're all set up")
                        : (ar
                            ? 'إنت جاهز ${percent.round()}%'
                            : "You're ${percent.round()}% set up"),
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                      ar
                          ? '$completed من $total خلصت'
                          : '$completed of $total done',
                      style: Theme.of(context).textTheme.bodySmall),
                  if (nextStepLabel != null) ...<Widget>[
                    const SizedBox(height: 8),
                    _NextStepChip(label: nextStepLabel!, isArabic: ar),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
      ),
    );
  }
}

class _NextStepChip extends StatelessWidget {
  const _NextStepChip({required this.label, this.isArabic = false});
  final String label;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.brandBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_back_rounded
                : Icons.arrow_forward_rounded,
            size: 14,
            color: AppColors.brandBlue,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              isArabic ? 'التالي: $label' : 'Next: $label',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.brandBlue,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadinessRingPainter extends CustomPainter {
  _ReadinessRingPainter({required this.fraction, required this.track});

  final double fraction;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 6;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - stroke) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(center, radius, trackPaint);

    if (fraction <= 0) return;

    final Paint progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: <Color>[
          AppColors.brandBlue,
          AppColors.brandTeal,
          AppColors.positive,
        ],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(_ReadinessRingPainter old) =>
      old.fraction != fraction || old.track != track;
}

// ─────────────────────────────────────────────────────────────────────────
// Best customers — who brings in the most
// ─────────────────────────────────────────────────────────────────────────

/// "Your best customers" — top customers by amount billed in the period.
/// Already sorted by the backend (highest first). Each row shows a share bar
/// (relative to the top customer) that animates in, plus an "owes you" tag
/// when they still have an open balance.
class BestCustomersCard extends StatelessWidget {
  const BestCustomersCard({
    required this.customers,
    required this.currencyCode,
    this.maxRows = 3,
    super.key,
  });

  final List<TopCustomer> customers;
  final String currencyCode;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final List<TopCustomer> rows = customers.take(maxRows).toList();
    final double top = rows.isEmpty
        ? 0
        : rows.map((TopCustomer c) => c.total).reduce(math.max);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < rows.length; i++)
              _CustomerRow(
                rank: i + 1,
                customer: rows[i],
                fraction: top <= 0 ? 0 : rows[i].total / top,
                currencyCode: currencyCode,
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({
    required this.rank,
    required this.customer,
    required this.fraction,
    required this.currencyCode,
  });

  final int rank;
  final TopCustomer customer;
  final double fraction;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final bool owes = customer.outstanding > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _RankBadge(rank: rank),
              const SizedBox(width: 10),
              Expanded(
                child: Text(customer.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              Text(
                formatMoney(customer.total, currencyCode: currencyCode),
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedFraction(
            value: fraction.clamp(0.0, 1.0),
            builder: (BuildContext context, double v) => _ShareBar(
              fraction: v,
              color: AppColors.brandBlue,
            ),
          ),
          if (owes) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              ar
                  ? 'لسه عليه ${formatMoney(customer.outstanding, currencyCode: currencyCode)}'
                  : 'Still owes you '
                      '${formatMoney(customer.outstanding, currencyCode: currencyCode)}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.warning),
            ),
          ],
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: AppColors.wordmarkGradient),
      ),
      child: Text(
        '$rank',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// A rounded track + fill bar used by customer share and aging rows.
class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Purely a visual proportion cue — keep it out of the screen-reader order.
    return ExcludeSemantics(
      child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Stack(
        children: <Widget>[
          Container(height: 6, color: Theme.of(context).dividerColor),
          FractionallySizedBox(
            widthFactor: fraction.clamp(0.0, 1.0),
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: color,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// When you'll get paid — receivables aging as human buckets
// ─────────────────────────────────────────────────────────────────────────

/// "When you'll get paid" — the receivables aging buckets, relabelled in plain
/// language and drawn as animated bars sized against the biggest bucket.
class MoneyOnTheWayCard extends StatelessWidget {
  const MoneyOnTheWayCard({
    required this.buckets,
    required this.currencyCode,
    super.key,
  });

  final List<AgingBucket> buckets;
  final String currencyCode;

  // Human, non-accountant labels for each backend bucket key.
  static const Map<String, String> _labels = <String, String>{
    'not_due': 'On track',
    'no_due_date': 'No date set',
    '1_30': 'A little late',
    '31_60': 'Late (1–2 months)',
    '61_90': 'Late (2–3 months)',
    '90_plus': 'Very late (3+ months)',
  };

  static const Map<String, String> _labelsAr = <String, String>{
    'not_due': 'في الوقت',
    'no_due_date': 'من غير تاريخ',
    '1_30': 'متأخر شوية',
    '31_60': 'متأخر (شهر–شهرين)',
    '61_90': 'متأخر (شهرين–٣ شهور)',
    '90_plus': 'متأخر جدًا (+٣ شهور)',
  };

  static Color _colorFor(String key) => switch (key) {
        'not_due' || 'no_due_date' => AppColors.positive,
        '1_30' => AppColors.warning,
        _ => AppColors.negative,
      };

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    // Only buckets with money in them matter here; this is a compact, scannable
    // snapshot, not a full aging table.
    final List<AgingBucket> active =
        buckets.where((AgingBucket b) => b.total > 0).toList();
    if (active.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(
            ar ? 'مفيش فلوس متأخرة — كله تمام.' : "You're all caught up.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }
    // Proportions for the single stacked bar (visual only — no new money
    // figure is derived or shown from this sum).
    final double sum =
        active.fold<double>(0, (double a, AgingBucket b) => a + b.total);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // One stacked bar: each segment's width is its share of the total.
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    children: <Widget>[
                      for (final AgingBucket b in active)
                        Expanded(
                          flex: sum <= 0
                              ? 1
                              : math.max(1, (b.total / sum * 1000).round()),
                          child: Container(color: _colorFor(b.label)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Compact legend: colour dot + plain label + this bucket's amount.
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: <Widget>[
                for (final AgingBucket b in active)
                  _AgingLegend(
                    color: _colorFor(b.label),
                    label: (ar ? _labelsAr[b.label] : _labels[b.label]) ??
                        b.label,
                    amount: formatMoney(b.total, currencyCode: currencyCode),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AgingLegend extends StatelessWidget {
  const _AgingLegend({
    required this.color,
    required this.label,
    required this.amount,
  });

  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label · ',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          amount,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Money on its way — cash-flow forecast
// ─────────────────────────────────────────────────────────────────────────

/// The next-[days] "money on its way to you" forecast. Big expected total
/// (counts up) with a plain-language breakdown of where it's coming from.
class CashForecastCard extends StatelessWidget {
  const CashForecastCard({
    required this.forecast,
    required this.currencyCode,
    this.days = 90,
    super.key,
  });

  final CashFlowForecast forecast;
  final String currencyCode;
  final int days;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.savings_outlined,
                    size: 16, color: AppColors.positive),
                const SizedBox(width: 6),
                Text(
                    ar
                        ? 'متوقع خلال الـ $days يوم الجاية'
                        : 'Expected in the next $days days',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              container: true,
              // The caption row above already speaks the timeframe; here we
              // announce just the settled total so it isn't read digit-by-digit
              // while the count-up runs.
              label: formatMoney(forecast.expectedTotal,
                  currencyCode: currencyCode),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedCountText.money(
                  forecast.expectedTotal,
                  currencyCode: currencyCode,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800, fontSize: 26),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ForecastSource(
                    label: ar ? 'من فواتير مش مدفوعة' : 'From unpaid invoices',
                    amount: forecast.fromOpenInvoices,
                    currencyCode: currencyCode,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ForecastSource(
                    label: ar ? 'من أقساط' : 'From payment plans',
                    amount: forecast.fromInstallments,
                    currencyCode: currencyCode,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastSource extends StatelessWidget {
  const _ForecastSource({
    required this.label,
    required this.amount,
    required this.currencyCode,
  });

  final String label;
  final double amount;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            formatMoney(amount, currencyCode: currencyCode),
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// How this month's going — monthly position
// ─────────────────────────────────────────────────────────────────────────

/// "How this month's going" — money in vs money out for a typical month.
/// [MonthlyPosition.burning] is true when spending outpaces earning.
class MonthlyPositionCard extends StatelessWidget {
  const MonthlyPositionCard({required this.position, super.key});

  final MonthlyPosition position;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final String cur = position.currencyCode;
    final bool burning = position.burning;
    final Color netColor = burning ? AppColors.negative : AppColors.positive;
    final double inAmt = position.monthlyRevenue;
    final double outAmt = position.monthlyExpenses;
    // Bars are sized against the larger of the two so the relationship (in vs
    // out) reads at a glance. Visual proportion only.
    final double peak = math.max(inAmt, outAmt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _FlowBar(
              label: ar ? 'داخل' : 'Money in',
              value: formatMoney(inAmt, currencyCode: cur),
              fraction: peak <= 0 ? 0 : inAmt / peak,
              colors: const <Color>[AppColors.brandBlue, AppColors.positive],
            ),
            const SizedBox(height: 16),
            _FlowBar(
              label: ar ? 'خارج' : 'Money out',
              value: formatMoney(outAmt, currencyCode: cur),
              fraction: peak <= 0 ? 0 : outAmt / peak,
              colors: const <Color>[AppColors.warning, AppColors.negative],
            ),
            const SizedBox(height: 18),
            // Prominent net strip — the answer, tone-coloured.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: netColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: netColor.withValues(alpha: 0.30)),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    burning
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                    color: netColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      burning
                          ? (ar
                              ? 'بتصرف أكتر من اللي بتكسب'
                              : "You're spending more than you make")
                          : (ar
                              ? 'اللي بتحتفظ بيه الشهر ده'
                              : 'What you keep this month'),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedCountText.money(
                    position.monthlyNet,
                    currencyCode: cur,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: netColor, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One labelled in/out row: label + amount on top, an animated gradient bar
/// beneath sized to its share of the larger flow.
class _FlowBar extends StatelessWidget {
  const _FlowBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.colors,
  });

  final String label;
  final String value;
  final double fraction;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // The bar fills on entrance; isolate its layer so the tween never
        // repaints the label/value row above or the sibling bar / net strip
        // below (matters most on low-end Android during the entrance cascade).
        RepaintBoundary(
          child: AnimatedFraction(
            value: fraction.clamp(0.0, 1.0),
            builder: (BuildContext context, double v) =>
                _GradientBar(fraction: v, colors: colors),
          ),
        ),
      ],
    );
  }
}

/// Rounded track with a gradient fill. Sibling of [_ShareBar] but taller and
/// brand-gradient-filled for the monthly-position visualisation.
class _GradientBar extends StatelessWidget {
  const _GradientBar({required this.fraction, required this.colors});

  final double fraction;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: <Widget>[
            Container(height: 10, color: Theme.of(context).dividerColor),
            FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0),
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: colors,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Smart tips — the ranked, action-oriented assistant strip
// ─────────────────────────────────────────────────────────────────────────

/// Accent colour for a tip's [SmartTipTone].
Color _tipToneColor(SmartTipTone tone) => switch (tone) {
      SmartTipTone.positive => AppColors.positive,
      SmartTipTone.info => AppColors.brandBlue,
      SmartTipTone.warning => AppColors.warning,
      SmartTipTone.urgent => AppColors.negative,
    };

/// Leading glyph for a tip's tone.
IconData _tipToneIcon(SmartTipTone tone) => switch (tone) {
      SmartTipTone.positive => Icons.check_circle_outline_rounded,
      SmartTipTone.info => Icons.lightbulb_outline_rounded,
      SmartTipTone.warning => Icons.error_outline_rounded,
      SmartTipTone.urgent => Icons.priority_high_rounded,
    };

/// "Smart tips" — the ranked insights from `GetSmartTips`, rendered in the
/// order given (already ranked). Each is tone-coloured; tips that carry an
/// action are tappable and route via [onTapTip] (the page owns navigation).
/// Reads like a helpful assistant, not a wall of warnings.
class SmartTipsCard extends StatelessWidget {
  const SmartTipsCard({
    required this.tips,
    required this.isArabic,
    this.onTapTip,
    this.maxTips = 3,
    super.key,
  });

  final List<SmartTip> tips;
  final bool isArabic;
  final void Function(SmartTip tip)? onTapTip;
  final int maxTips;

  @override
  Widget build(BuildContext context) {
    final List<SmartTip> rows = tips.take(maxTips).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: <Widget>[
            for (int i = 0; i < rows.length; i++) ...<Widget>[
              if (i > 0)
                Divider(
                  height: 1,
                  indent: 46,
                  color: Theme.of(context).dividerColor,
                ),
              _SmartTipRow(
                tip: rows[i],
                isArabic: isArabic,
                onTap: onTapTip,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SmartTipRow extends StatelessWidget {
  const _SmartTipRow({
    required this.tip,
    required this.isArabic,
    this.onTap,
  });

  final SmartTip tip;
  final bool isArabic;
  final void Function(SmartTip tip)? onTap;

  @override
  Widget build(BuildContext context) {
    final Color tone = _tipToneColor(tip.tone);
    final String message = tip.message(isArabic: isArabic);
    final String? actionLabel = tip.actionLabel(isArabic: isArabic);
    final bool tappable = tip.action != SmartTipAction.none && onTap != null;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: tappable
            ? () {
                HapticFeedback.selectionClick();
                onTap!(tip);
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(_tipToneIcon(tip.tone), size: 16, color: tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      message,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
                    ),
                    if (actionLabel != null && tappable) ...<Widget>[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              actionLabel,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: tone,
                                      fontWeight: FontWeight.w700),
                            ),
                          ),
                          Icon(
                            rtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 16,
                            color: tone,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
