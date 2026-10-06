import '../../../../core/utils/money_formatter.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../entities/home_summary.dart';
import '../entities/smart_tip.dart';

/// The signals the tips engine reasons over — all optional, because any Home
/// section may have failed to load. The engine derives tips from whatever is
/// available.
class SmartTipsInput {
  final HomeSummary? summary;
  final List<TopCustomer>? topCustomers;
  final List<AgingBucket>? aging;
  final MonthlyPosition? monthlyPosition;

  const SmartTipsInput({
    this.summary,
    this.topCustomers,
    this.aging,
    this.monthlyPosition,
  });
}

/// Derives a RANKED, capped list of genuinely useful, action-oriented tips
/// from data the Home screen already has — no extra network call. Pure and
/// deterministic (easy to unit-test the thresholds/ranking). Returns an empty
/// list when nothing is worth saying, so the card can show a calm empty state.
class GetSmartTips {
  const GetSmartTips();

  /// Overdue aging buckets (excludes not-yet-due / no-due-date).
  static const Set<String> _overdueBuckets = <String>{
    '1_30',
    '31_60',
    '61_90',
    '90_plus',
  };

  /// Thresholds (kept here so tests pin them).
  static const double lowCollectionRateThreshold = 70; // %
  static const double spendingUpThreshold = 10; // % MoM
  static const double lowRunwayMonths = 3;

  static const int maxTips = 3;

  List<SmartTip> call(SmartTipsInput input) {
    final List<_ScoredTip> candidates = <_ScoredTip>[];

    _addOverdue(candidates, input);
    _addTopDebtor(candidates, input);
    _addLowCollection(candidates, input);
    _addBurnRate(candidates, input);
    _addSpendingUp(candidates, input);
    _addPositive(candidates, input);

    candidates.sort((_ScoredTip a, _ScoredTip b) => b.score.compareTo(a.score));
    return candidates
        .take(maxTips)
        .map((_ScoredTip s) => s.tip)
        .toList(growable: false);
  }

  // Tier * 1e9 + impact amount => tier dominates, amount breaks ties.
  double _score(double tier, double impact) => tier * 1e9 + impact.abs();

  void _addOverdue(List<_ScoredTip> out, SmartTipsInput input) {
    final List<AgingBucket>? aging = input.aging;
    if (aging == null) return;
    int count = 0;
    double total = 0;
    bool has90Plus = false;
    for (final AgingBucket b in aging) {
      if (_overdueBuckets.contains(b.label)) {
        count += b.count;
        total += b.total;
        if (b.label == '90_plus' && b.count > 0) has90Plus = true;
      }
    }
    if (count <= 0) return;
    final String cur = input.summary?.currencyCode ?? 'EGP';
    final String money = formatMoney(total, currencyCode: cur);
    out.add(_ScoredTip(
      _score(5, total),
      SmartTip(
        messageEn: '$count ${count == 1 ? 'invoice is' : 'invoices are'} '
            'overdue — a quick reminder could bring in $money.',
        messageAr: '$count ${count == 1 ? 'فاتورة متأخرة' : 'فواتير متأخرة'} — '
            'تذكير بسيط ممكن يرجّعلك $money.',
        actionLabelEn: 'Send reminders',
        actionLabelAr: 'أرسل تذكير',
        action: SmartTipAction.invoices,
        tone: has90Plus ? SmartTipTone.urgent : SmartTipTone.warning,
      ),
    ));
  }

  void _addTopDebtor(List<_ScoredTip> out, SmartTipsInput input) {
    final List<TopCustomer>? customers = input.topCustomers;
    if (customers == null || customers.isEmpty) return;
    final List<TopCustomer> withDebt = customers
        .where((TopCustomer c) => c.outstanding > 0)
        .toList()
      ..sort((TopCustomer a, TopCustomer b) =>
          b.outstanding.compareTo(a.outstanding));
    if (withDebt.isEmpty) return;
    final TopCustomer top = withDebt.first;
    final String cur = input.summary?.currencyCode ?? 'EGP';
    final String money = formatMoney(top.outstanding, currencyCode: cur);
    out.add(_ScoredTip(
      _score(4, top.outstanding),
      SmartTip(
        messageEn: '${top.name} owes you $money — the biggest open balance. '
            'Nudge them first.',
        messageAr: '${top.name} عليه $money — أكبر رصيد مفتوح. تابعه الأول.',
        actionLabelEn: 'View customer',
        actionLabelAr: 'افتح العميل',
        action: SmartTipAction.customers,
        actionArg: top.customerId.isEmpty ? null : top.customerId,
        tone: SmartTipTone.warning,
      ),
    ));
  }

  void _addLowCollection(List<_ScoredTip> out, SmartTipsInput input) {
    final HomeSummary? s = input.summary;
    if (s == null || s.revenue <= 0) return;
    // Null rate => no invoices issued in-period; there is nothing to chase.
    final double? rate = s.collectionRate;
    if (rate == null || rate >= lowCollectionRateThreshold) return;
    final double toChase = (s.revenue - s.collected).clamp(0, double.infinity);
    final String money = formatMoney(toChase, currencyCode: s.currencyCode);
    out.add(_ScoredTip(
      _score(3, toChase),
      SmartTip(
        messageEn: "You've collected ${rate.round()}% of what you "
            'billed — $money still to chase.',
        messageAr: 'حصّلت ${rate.round()}% من اللي فوترته — '
            'لسه $money محتاج تحصّلهم.',
        actionLabelEn: 'Chase payments',
        actionLabelAr: 'تابع التحصيل',
        action: SmartTipAction.invoices,
        tone: SmartTipTone.warning,
      ),
    ));
  }

  void _addBurnRate(List<_ScoredTip> out, SmartTipsInput input) {
    final MonthlyPosition? m = input.monthlyPosition;
    if (m == null || !m.burning || m.monthlyBurn <= 0) return;
    final String cur = input.summary?.currencyCode ?? m.currencyCode;
    final String money = formatMoney(m.monthlyBurn, currencyCode: cur);
    final bool lowRunway =
        m.runwayMonths != null && m.runwayMonths! < lowRunwayMonths;
    final String runwayEn = lowRunway
        ? ' At this rate you have about ${_trimNum(m.runwayMonths!)} months of runway.'
        : '';
    final String runwayAr = lowRunway
        ? ' بالمعدل ده عندك حوالي ${_trimNum(m.runwayMonths!)} شهور بس.'
        : '';
    out.add(_ScoredTip(
      _score(lowRunway ? 5 : 4, m.monthlyBurn),
      SmartTip(
        messageEn:
            "You're spending $money more than you collect each month — worth "
            'a look.$runwayEn',
        messageAr: 'بتصرف $money أكتر من اللي بتحصّله كل شهر — محتاج تراجع.'
            '$runwayAr',
        actionLabelEn: 'Review spending',
        actionLabelAr: 'راجع المصروفات',
        action: SmartTipAction.expenses,
        tone: lowRunway ? SmartTipTone.urgent : SmartTipTone.warning,
      ),
    ));
  }

  void _addSpendingUp(List<_ScoredTip> out, SmartTipsInput input) {
    final HomeSummary? s = input.summary;
    final MonthlyPosition? m = input.monthlyPosition;
    // Skip if the burn-rate tip already covers spending.
    if (m != null && m.burning) return;
    final double? pct = s?.expensesChangePct;
    if (pct == null || pct <= spendingUpThreshold) return;
    out.add(_ScoredTip(
      _score(2, pct),
      SmartTip(
        messageEn: 'Your spending is up ${pct.round()}% vs last month — worth '
            'a look.',
        messageAr: 'مصروفاتك زادت ${pct.round()}% عن الشهر اللي فات — محتاج '
            'تراجع.',
        actionLabelEn: 'Review spending',
        actionLabelAr: 'راجع المصروفات',
        action: SmartTipAction.expenses,
        tone: SmartTipTone.info,
      ),
    ));
  }

  void _addPositive(List<_ScoredTip> out, SmartTipsInput input) {
    final HomeSummary? s = input.summary;
    if (s == null || s.netProfit <= 0) return;
    final String money = formatMoney(s.netProfit, currencyCode: s.currencyCode);
    final double up = s.netProfitChangePct ?? 0;
    final bool grew = up > 0;
    out.add(_ScoredTip(
      _score(1, s.netProfit),
      SmartTip(
        messageEn: grew
            ? 'You kept $money this month — up ${up.round()}%. Nice.'
            : 'You kept $money this month — nice work.',
        messageAr: grew
            ? 'احتفظت بـ $money الشهر ده — بزيادة ${up.round()}%. تمام.'
            : 'احتفظت بـ $money الشهر ده — شغل كويس.',
        action: SmartTipAction.none,
        tone: SmartTipTone.positive,
      ),
    ));
  }

  /// "2.0" -> "2", "2.5" -> "2.5".
  static String _trimNum(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();
}

class _ScoredTip {
  const _ScoredTip(this.score, this.tip);
  final double score;
  final SmartTip tip;
}
