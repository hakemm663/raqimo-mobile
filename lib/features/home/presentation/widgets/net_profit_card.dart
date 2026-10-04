import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/animated_count_text.dart';
import '../../domain/entities/home_summary.dart';

/// The hero card at the top of the Home screen: net profit on a premium
/// blue→emerald gradient. It's the single number a business owner checks
/// first, so it gets the boldest treatment on the screen.
///
/// NOTE: `summary.netProfit` is CASH-basis (collected − expenses), straight
/// from the backend — it intentionally will not equal Revenue − Expenses. The
/// caption spells that out so the figure never reads as accrual profit.
class NetProfitCard extends StatelessWidget {
  const NetProfitCard({required this.summary, super.key});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    // Null => no prior basis (e.g. first month): HIDE the chip and omit the
    // trend from the spoken label, rather than claiming "No change".
    final double? pct = summary.netProfitChangePct;
    final bool hasChange = pct != null;
    final bool flat = hasChange && pct.abs() < 0.05;
    final bool up = hasChange && pct > 0;
    final bool isLoss = summary.netProfit < 0;

    // A single spoken sentence for the hero: what the number means, the value,
    // and its trend — read as one node so a screen reader never announces the
    // animating count digits mid-tween.
    final String moneyLabel =
        formatMoney(summary.netProfit, currencyCode: summary.currencyCode);
    final String meaning = ar ? 'اللي احتفظت بيه' : 'Money you kept';
    final String? trend = !hasChange
        ? null
        : flat
            ? (ar
                ? 'من غير تغيير عن الشهر اللي فات'
                : 'no change vs last month')
            : (ar
                ? '${formatChangePct(pct)} عن الشهر اللي فات'
                : '${formatChangePct(pct)} vs last month');
    final String semanticLabel = trend == null
        ? '$meaning, $moneyLabel'
        : '$meaning, $moneyLabel, $trend';

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: _buildCard(context, ar, pct, hasChange, flat, up, isLoss),
    );
  }

  Widget _buildCard(BuildContext context, bool ar, double? pct, bool hasChange,
      bool flat, bool up, bool isLoss) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.positive.withValues(alpha: 0.14),
            blurRadius: 30,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          // Decorative upward-arrow / growth motif in the corner.
          PositionedDirectional(
            end: -10,
            top: -12,
            child: Icon(
              Icons.trending_up_rounded,
              size: 96,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.account_balance_wallet_outlined,
                      size: 16, color: Colors.white.withValues(alpha: 0.9)),
                  const SizedBox(width: 6),
                  Text(
                    ar ? 'اللي احتفظت بيه' : 'Money you kept',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (isLoss) ...<Widget>[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        ar ? 'خسارة' : 'LOSS',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedCountText.money(
                  summary.netProfit,
                  currencyCode: summary.currencyCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // Plain-language reminder that this is cash kept (collected −
              // spent), so the hero never reads as revenue − expenses.
              Text(
                ar
                    ? 'اللي وصلك ناقص اللي صرفته'
                    : 'What came in, minus what you spent',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              // Only render the "vs last month" chip when there IS a prior
              // month to compare against; null => omit it entirely.
              if (hasChange) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        flat
                            ? Icons.remove
                            : (up
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded),
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        flat
                            ? (ar
                                ? 'زي الشهر اللي فات'
                                : 'No change vs last month')
                            : (ar
                                ? '${formatChangePct(pct!)} عن الشهر اللي فات'
                                : '${formatChangePct(pct!)} vs last month'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
