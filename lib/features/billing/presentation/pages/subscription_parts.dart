part of 'subscription_page.dart';

/// The one gradient card: which plan, until when, and the card that pays.
class _PlanHero extends StatelessWidget {
  const _PlanHero(this.state);
  final SubscriptionLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String lang = Localizations.localeOf(context).languageCode;
    final Subscription s = state.current;
    final Plan? plan = state.plan;
    final String? end = s.periodEnd == null ? null : formatDate(s.periodEnd!);
    final String status = !s.isActive
        ? l.subEndedBody
        : s.isTrial
            ? localDigits(l.subTrialLeft(s.trialDaysLeft ?? 0))
            : s.isFree
                ? l.subNothingToRenew
                : end == null
                    ? l.subActive
                    : s.cancelAtPeriodEnd
                        ? l.subEndsOn(end)
                        : l.subRenewsOn(end);
    return RqHeroCard(
      label: l.subYourPlan,
      amount: !s.isActive
          ? l.subEndedName
          : s.isTrial
              ? l.subTrialName
              : s.isFree
                  ? l.subFree
                  : plan?.name(lang) ?? s.plan,
      subValues: <RqHeroSubValue>[
        if (s.isPaid && plan != null)
          RqHeroSubValue(label: l.subMonthly, value: formatMoney(plan.priceEgp, currencyCode: 'EGP')),
        if (s.isActive && s.cardLast4 != null) RqHeroSubValue(label: l.subPaidWith, value: l.subCard(s.cardLast4!)),
      ],
      child: Text(status, style: AppTextStyles.body.copyWith(color: Colors.white)),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.onCheck});
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          const RqIconTile(icon: Icons.hourglass_top_rounded, color: AppColors.warning, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.subWaiting, style: AppTextStyles.bodyStrong)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(l.subWaitingBody, style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.md),
        RqButton.secondary(label: l.subCheckAgain, size: RqButtonSize.small, expand: false, onPressed: onCheck),
      ]),
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard(this.usage);
  final PlanUsage usage;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime? reset = usage.invoicesReset;
    final List<Widget> rows = <Widget>[
      if (usage.invoices case final PlanUse u)
        _Use(Icons.receipt_long_outlined, AppColors.brandBlue, l.subUseInvoices, u,
            note: reset == null ? null : l.subResets(formatDate(reset))),
      if (usage.team case final PlanUse u) _Use(Icons.group_outlined, AppColors.brandTeal, l.subUseTeam, u),
      if (usage.aiToday case final PlanUse u) _Use(Icons.auto_awesome_outlined, AppColors.brandTeal, l.subUseAi, u),
      if (usage.messages case final int n)
        _Use(Icons.chat_outlined, AppColors.positive, l.subUseMessages, (used: n, limit: null), counted: false),
    ];
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.subUsage, style: AppTextStyles.bodyStrong),
        for (final Widget row in rows) Padding(padding: const EdgeInsets.only(top: AppSpacing.lg), child: row),
      ]),
    );
  }
}

/// Used and allowed, with a bar that turns amber when little is left.
class _Use extends StatelessWidget {
  const _Use(this.icon, this.color, this.label, this.use, {this.note, this.counted = true});
  final IconData icon;
  final Color color;
  final String label;
  final PlanUse use;
  final String? note;

  /// False for something the plan does not limit at all.
  final bool counted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextStyle soft =
        AppTextStyles.caption.copyWith(color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final double? share = useShare(use);
    final bool tight = share != null && share >= 0.8;
    final String used = formatNumber(use.used);
    final String? below = share == 1 ? <String>[l.subLimitReached, if (note != null) note!].join(' · ') : note;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      RqIconTile(icon: icon, color: color, size: 32),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpacing.sm, children: <Widget>[
            Text(label, style: AppTextStyles.body),
            Text(
              use.limit != null
                  ? l.subUsedOf(used, formatNumber(use.limit!))
                  : counted
                      ? l.subUnlimited(used)
                      : used,
              style: AppTextStyles.bodyStrong,
            ),
          ]),
          if (share != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: share),
                  duration: RqMotion.of(context, RqMotion.chart),
                  curve: RqMotion.standard,
                  builder: (_, double v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    color: tight ? AppColors.warning : color,
                    backgroundColor: dark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
            ),
          ],
          if (below != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(below, style: share == 1 ? soft.copyWith(color: AppColors.warning.ink(context)) : soft),
          ],
        ]),
      ),
    ]);
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan, {required this.current, required this.onChoose});
  final Plan plan;
  final bool current;

  /// Null while a payment starts, or when none can be taken.
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String lang = Localizations.localeOf(context).languageCode;
    final bool popular = plan.id == 'pro';
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          Expanded(child: Text(plan.name(lang), style: AppTextStyles.title)),
          if (current)
            RqStatusBadge(label: l.subCurrentPlan, tone: RqStatusTone.positive)
          else if (popular)
            RqStatusBadge(label: l.subPopular, tone: RqStatusTone.info),
        ]),
        const SizedBox(height: AppSpacing.xs),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: AppSpacing.sm, children: <Widget>[
          Text(formatMoney(plan.priceEgp, currencyCode: 'EGP'), style: AppTextStyles.metricValue),
          Text(l.subPriceMonth, style: AppTextStyles.caption),
        ]),
        const SizedBox(height: AppSpacing.md),
        for (final String f in plan.features(lang))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              const Icon(Icons.check_rounded, size: 20, color: AppColors.positive),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(f, style: AppTextStyles.body)),
            ]),
          ),
        if (!current) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          if (popular)
            RqButton.primary(label: l.subChoose(plan.name(lang)), onPressed: onChoose)
          else
            RqButton.secondary(label: l.subChoose(plan.name(lang)), onPressed: onChoose),
        ],
      ]),
    );
  }
}

/// What will be paid, before the browser opens. True means pay.
class _Review extends StatelessWidget {
  const _Review(this.plan);
  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String price = formatMoney(plan.priceEgp, currencyCode: 'EGP');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      Text(plan.name(Localizations.localeOf(context).languageCode), style: AppTextStyles.title),
      Text('$price ${l.subPriceMonth}', style: AppTextStyles.metricValue),
      const SizedBox(height: AppSpacing.md),
      Text(l.subReviewBody, style: AppTextStyles.body),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
          label: l.subPay(price), icon: Icons.lock_outline_rounded, onPressed: () => Navigator.of(context).pop(true)),
    ]);
  }
}
