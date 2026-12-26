import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reports/domain/entities/report_summary.dart';
import '../cubit/owner_home_cubit.dart';
import 'owner_section.dart';

/// Block 4 — "Owed to you": the total outstanding, how much of it is late, an
/// aging bar (not due = blue, late = amber and darker the longer it is late),
/// and the three largest late balances. Every figure comes from the backend.
class OwnerOwedBlock extends StatelessWidget {
  const OwnerOwedBlock({required this.currencyCode, super.key});
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return OwnerSection(
      title: l.ownerOwedTitle,
      child: BlocBuilder<OwnerHomeCubit, OwnerHomeState>(
        buildWhen: (OwnerHomeState a, OwnerHomeState b) => a.owed != b.owed,
        builder: (BuildContext context, OwnerHomeState state) {
          return switch (state.owed) {
            SectionLoading<OwedData>() => const RqCard(child: SizedBox(height: 120, child: RqSkeletonList(lines: 3))),
            SectionOffline<OwedData>() => RqErrorState.offline(
                title: l.offlineStateTitle,
                message: l.offlineStateBody,
                retryLabel: l.retry,
                onRetry: () => context.read<OwnerHomeCubit>().load()),
            SectionError<OwedData>(:final String message) => RqErrorState(
                title: l.ownerSectionErrorTitle,
                message: message,
                retryLabel: l.retry,
                onRetry: () => context.read<OwnerHomeCubit>().load()),
            SectionEmpty<OwedData>() =>
              RqEmptyState(icon: Icons.verified_outlined, title: l.ownerOwedEmpty, message: l.ownerOwedEmptyMsg),
            SectionData<OwedData>(:final OwedData data) => _OwedCard(data: data, currencyCode: currencyCode),
          };
        },
      ),
    );
  }
}

/// Classifies an aging bucket and gives its bar colour. `not_due`/`no_due_date`
/// are blue; late buckets are amber and get darker as they age.
({bool late, Color color, String Function(AppLocalizations) label}) _bucketMeta(String key) {
  Color darken(double t) => Color.lerp(AppColors.warning, Colors.black, t)!;
  return switch (key) {
    'not_due' || 'no_due_date' => (
        late: false,
        color: AppColors.brandBlue,
        label: (AppLocalizations l) => l.ownerAgingNotDue
      ),
    '1_30' => (late: true, color: AppColors.warning, label: (AppLocalizations l) => l.ownerAging1_30),
    '31_60' => (late: true, color: darken(0.15), label: (AppLocalizations l) => l.ownerAging31_60),
    '61_90' => (late: true, color: darken(0.30), label: (AppLocalizations l) => l.ownerAging61_90),
    _ => (late: true, color: darken(0.45), label: (AppLocalizations l) => l.ownerAging90Plus),
  };
}

class _OwedCard extends StatelessWidget {
  const _OwedCard({required this.data, required this.currencyCode});
  final OwedData data;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<AgingBucket> buckets = data.aging.where((AgingBucket b) => b.total > 0).toList(growable: false);
    final double total = buckets.fold<double>(0, (double s, AgingBucket b) => s + b.total);
    final double late = buckets
        .where((AgingBucket b) => _bucketMeta(b.label).late)
        .fold<double>(0, (double s, AgingBucket b) => s + b.total);

    return RqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                  child: _Amount(
                      label: l.ownerOwedTotalLabel,
                      value: formatMoney(total, currencyCode: currencyCode),
                      strong: true)),
              if (late > 0)
                Expanded(
                    child: _Amount(
                        label: l.ownerOwedLateLabel,
                        value: formatMoney(late, currencyCode: currencyCode),
                        color: AppColors.warning)),
            ],
          ),
          if (total > 0) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _AgingBar(buckets: buckets, total: total),
          ],
          if (data.debtors.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            for (final TopDebtor d in data.debtors.take(3)) _DebtorRow(debtor: d, currencyCode: currencyCode),
          ],
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, this.color, this.strong = false});
  final String label;
  final String value;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label,
            style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(value,
            style: (strong ? t.titleLarge : t.titleMedium)
                ?.copyWith(fontWeight: FontWeight.w800, color: color?.ink(context)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _AgingBar extends StatelessWidget {
  const _AgingBar({required this.buckets, required this.total});
  final List<AgingBucket> buckets;
  final double total;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 10,
            child: Row(
              children: <Widget>[
                for (final AgingBucket b in buckets)
                  Expanded(
                      flex: ((b.total / total) * 1000).round().clamp(1, 1000),
                      child: ColoredBox(color: _bucketMeta(b.label).color)),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final AgingBucket b in buckets)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: _bucketMeta(b.label).color, shape: BoxShape.circle)),
                  const SizedBox(width: AppSpacing.xs),
                  Text(_bucketMeta(b.label).label(l),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _DebtorRow extends StatelessWidget {
  const _DebtorRow({required this.debtor, required this.currencyCode});
  final TopDebtor debtor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(debtor.name,
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatMoney(debtor.outstanding, currencyCode: currencyCode),
            style: t.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w800, color: debtor.isLate ? AppColors.warning.ink(context) : null),
          ),
        ],
      ),
    );
  }
}
