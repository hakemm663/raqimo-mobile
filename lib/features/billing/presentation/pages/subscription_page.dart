import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/raqimo_app_bar.dart';
import '../../../../core/widgets/raqimo_button.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../cubit/subscription_cubit.dart';
import '../cubit/subscription_state.dart';
import '../../../../core/widgets/raqimo_bottom_nav_bar.dart';

class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubscriptionCubit>(
      create: (_) => getIt<SubscriptionCubit>()..load(),
      child: const _SubscriptionView(),
    );
  }
}

class _SubscriptionView extends StatelessWidget {
  const _SubscriptionView();

  /// Per-plan selling points (the backend defines price/limit; copy lives here).
  static const Map<String, List<String>> _perks = <String, List<String>>{
    'free': <String>[
      'Up to 10 invoices / month',
      'Expense tracking',
      'Basic dashboard',
    ],
    'pro': <String>[
      'Unlimited invoices',
      'AI Accountant (full access)',
      'Advanced reports & analysis',
      'PDF & WhatsApp invoice sharing',
    ],
    'business': <String>[
      'Everything in Pro',
      'Team members & roles',
      'Priority support',
      'Multi-business',
    ],
  };

  Future<void> _upgrade(BuildContext context, Plan plan) async {
    final SubscriptionCubit cubit = context.read<SubscriptionCubit>();
    final String? url = await cubit.checkout(plan.id);
    if (!context.mounted) return;
    if (url == null) {
      // Checkout URL unavailable — guide the user to email support instead of
      // showing a generic error (matches the web's graceful fallback).
      await showDialog<void>(
        context: context,
        builder: (BuildContext ctx) => AlertDialog.adaptive(
          title: const Text('Upgrade your plan'),
          content: const Text(
            'Online checkout is temporarily unavailable.\n\n'
            'Email us at raqimosupport@gmail.com and we\'ll upgrade your '
            'account within one business day.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                final Uri mail = Uri(
                  scheme: 'mailto',
                  path: 'raqimosupport@gmail.com',
                  queryParameters: <String, String>{
                    'subject': 'Upgrade to ${plan.nameEn}',
                  },
                );
                await launchUrl(mail);
              },
              child: const Text('Send email'),
            ),
          ],
        ),
      );
      return;
    }
    final Uri uri = Uri.parse(url);
    final bool ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      AppSnackbar.error(context, 'Could not open the payment page');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pushed detail route: RaqimoAppBar (back + title only; no brand cluster).
      appBar: const RaqimoAppBar(title: 'Subscription'),
      body: BlocBuilder<SubscriptionCubit, SubscriptionState>(
        builder: (BuildContext context, SubscriptionState state) {
          return switch (state) {
            SubscriptionLoading() =>
              const Center(child: CircularProgressIndicator()),
            SubscriptionError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<SubscriptionCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            SubscriptionLoaded() => _Loaded(
                state: state,
                perks: _perks,
                onUpgrade: (Plan p) => _upgrade(context, p),
              ),
          };
        },
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded(
      {required this.state, required this.perks, required this.onUpgrade});
  final SubscriptionLoaded state;
  final Map<String, List<String>> perks;
  final ValueChanged<Plan> onUpgrade;

  @override
  Widget build(BuildContext context) {
    final Subscription sub = state.current;
    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 8, 16, RaqimoBottomNavBar.listClearance(context)),
      children: <Widget>[
        _CurrentPlanBanner(sub: sub),
        const SizedBox(height: 20),
        Text('Choose your plan',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        for (final Plan plan in state.plans)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PlanCard(
              plan: plan,
              perks: perks[plan.id] ?? const <String>[],
              isCurrent: sub.plan == plan.id,
              busy: state.checkoutInProgressPlanId == plan.id,
              onUpgrade: () => onUpgrade(plan),
            ),
          ),
        const SizedBox(height: 8),
        if (sub.isPaid && !sub.cancelAtPeriodEnd)
          Center(
            child: TextButton(
              onPressed: () => _confirmCancel(context),
              style: TextButton.styleFrom(foregroundColor: AppColors.negative),
              child: const Text('Cancel subscription'),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final SubscriptionCubit cubit = context.read<SubscriptionCubit>();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: const Text('Cancel subscription?'),
        content: const Text(
            'Your plan stays active until the end of the current period, then '
            'reverts to Free.'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep plan')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.negative),
            child: const Text('Cancel plan'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final String? err = await cubit.cancel();
      if (err != null && context.mounted) {
        AppSnackbar.error(context, err);
      }
    }
  }
}

class _CurrentPlanBanner extends StatelessWidget {
  const _CurrentPlanBanner({required this.sub});
  final Subscription sub;

  @override
  Widget build(BuildContext context) {
    final String planName = sub.plan[0].toUpperCase() + sub.plan.substring(1);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.heroGradient),
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Current plan',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 4),
          Text('$planName${sub.isActive ? '' : ' · ${sub.status}'}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800)),
          if (sub.currentPeriodEnd != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              sub.cancelAtPeriodEnd
                  ? 'Ends ${_fmt(sub.currentPeriodEnd!)}'
                  : 'Renews ${_fmt(sub.currentPeriodEnd!)}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.perks,
    required this.isCurrent,
    required this.busy,
    required this.onUpgrade,
  });

  final Plan plan;
  final List<String> perks;
  final bool isCurrent;
  final bool busy;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool highlight = plan.id == 'pro';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent
              ? AppColors.brand
              : (highlight
                  ? AppColors.brand.withValues(alpha: 0.4)
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(plan.nameEn,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              if (highlight) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Popular',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand)),
                ),
              ],
              const Spacer(),
              if (isCurrent)
                const Icon(Icons.check_circle, color: AppColors.brand),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                plan.isFree
                    ? 'Free'
                    : formatMoney(plan.priceEgp, currencyCode: 'EGP'),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (!plan.isFree)
                Text(' / month', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          for (final String perk in perks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.check_rounded,
                      size: 16, color: AppColors.positive),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(perk,
                          style: Theme.of(context).textTheme.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: 14),
          if (isCurrent)
            const RaqimoButton.outline(
              onPressed: null,
              label: 'Current plan',
            )
          else if (!plan.isFree)
            RaqimoButton.filled(
              onPressed: busy ? null : onUpgrade,
              label: 'Upgrade to ${plan.nameEn}',
              loading: busy,
            ),
        ],
      ),
    );
  }
}
