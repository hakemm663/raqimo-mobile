import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../cubit/subscription_cubit.dart';
import '../cubit/subscription_state.dart';

part 'subscription_parts.dart';

/// The plan of this business. While it runs: what is used of it. Once it
/// ended: the plans, to choose one and pay.
class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SubscriptionCubit>(
        create: (_) => getIt<SubscriptionCubit>()..load(),
        child: const _SubscriptionView(),
      );
}

class _SubscriptionView extends StatefulWidget {
  const _SubscriptionView();

  @override
  State<_SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<_SubscriptionView> {
  /// Someone who pays sees the other plans only when asking for them.
  bool _showPlans = false;
  bool _busy = false;

  /// Paying happens in the browser, so coming back is the moment to ask.
  late final AppLifecycleListener _life = AppLifecycleListener(onResume: _check);

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final CheckoutStatus? status = await context.read<SubscriptionCubit>().checkPayment();
    if (!mounted) return;
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (status == CheckoutStatus.paid) {
      setState(() => _showPlans = false);
      AppSnackbar.success(context, l.subPaid);
    } else if (status == CheckoutStatus.failed) {
      AppSnackbar.error(context, l.subPayFailed);
    }
  }

  Future<void> _choose(Plan plan) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? pay = await RqSheet.show<bool>(context: context, title: l.subReview, builder: (_) => _Review(plan));
    if (pay != true || !mounted) return;
    setState(() => _busy = true);
    final Either<Failure, String> r = await context.read<SubscriptionCubit>().checkout(plan.id);
    if (!mounted) return;
    setState(() => _busy = false);
    await r.fold(
      (Failure f) async => AppSnackbar.error(context, failureText(l, f)),
      (String url) async {
        final bool opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        if (!opened && mounted) AppSnackbar.error(context, l.subCouldNotOpenPayment);
      },
    );
  }

  Future<void> _stop() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool yes = await RqDialog.confirm(
          context: context,
          title: l.subStopTitle,
          message: l.subStopBody,
          confirmLabel: l.subStop,
          cancelLabel: l.subKeepPlan,
          destructive: true,
        ) ??
        false;
    if (!yes || !mounted) return;
    final Failure? f = await context.read<SubscriptionCubit>().cancel();
    if (!mounted) return;
    f == null ? AppSnackbar.success(context, l.subStopped) : AppSnackbar.error(context, failureText(l, f));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.menuSubscription),
      body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
        builder: (BuildContext context, SubscriptionState s) => switch (s) {
          SubscriptionLoading() => const RqSkeletonPage(hero: true),
          SubscriptionError(:final Failure failure) => Center(
              child: RqErrorState(
                title: l.subLoadError,
                message: failureText(l, failure),
                retryLabel: l.retry,
                onRetry: () => context.read<SubscriptionCubit>().load(),
              ),
            ),
          SubscriptionLoaded() => RqRefresh(
              onRefresh: () => context.read<SubscriptionCubit>().load(quiet: true),
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, pageBottomPadding(context)),
                children: _parts(l, s),
              ),
            ),
        },
      ),
    );
  }

  List<Widget> _parts(AppLocalizations l, SubscriptionLoaded s) {
    final Subscription sub = s.current;
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    return <Widget>[
      _PlanHero(s),
      if (s.waitingFor != null) ...<Widget>[gap, _Waiting(onCheck: _check)],
      if (s.usage case final PlanUsage u when !u.isEmpty) ...<Widget>[gap, _UsageCard(u)],
      if (s.canBuy && s.plans.isNotEmpty) ...<Widget>[
        gap,
        if (sub.isPaid && !_showPlans)
          RqButton.secondary(label: l.subChange, onPressed: () => setState(() => _showPlans = true))
        else ...<Widget>[
          Text(l.subChoosePlan, style: AppTextStyles.title),
          for (final Plan p in s.plans)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: _PlanCard(p,
                  current: sub.isPaid && p.id == sub.plan,
                  onChoose: _busy || !p.cardPayments ? null : () => _choose(p)),
            ),
          if (!s.plans.any((Plan p) => p.cardPayments)) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(l.subCheckoutUnavailableBody, style: AppTextStyles.body),
          ],
        ],
      ] else if (!sub.isActive) ...<Widget>[
        gap,
        Text(l.subNotHere, style: AppTextStyles.body)
      ],
      if (sub.isPaid && !sub.cancelAtPeriodEnd && sub.periodEnd != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        RqButton.ghost(label: l.subStop, onPressed: _stop),
      ],
    ];
  }
}
