import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/workspace_entities.dart';
import '../cubit/workspace_cubits.dart';

/// What the employee's own file holds: shift, leave left, documents, goals.
class MyHrPage extends StatelessWidget {
  const MyHrPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MyHrCubit>(
        create: (_) => getIt<MyHrCubit>()..load(),
        child: const MyHrView(),
      );
}

@visibleForTesting
class MyHrView extends StatelessWidget {
  const MyHrView({super.key});

  Future<void> _open(BuildContext context, String id) async {
    final String failed = AppLocalizations.of(context)!.empDocOpenError;
    final String? url = await context.read<MyHrCubit>().documentUrl(id);
    if (url == null) return;
    bool ok = false;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) AppSnackbar.error(context, failed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      // A tab for some employees, a pushed page for others.
      appBar: Navigator.of(context).canPop() ? RqAppBar(title: l.moreMyFile) : RqBrandBar(title: l.moreMyFile),
      body: BlocConsumer<MyHrCubit, OsState<MyHr>>(
        listener: (BuildContext context, OsState<MyHr> s) {
          if (s case OsLoaded<MyHr>(:final Failure actionError)) {
            AppSnackbar.error(context, failureText(l, actionError));
          }
        },
        builder: (BuildContext context, OsState<MyHr> s) => switch (s) {
          OsLoading<MyHr>() => const RqSkeletonPage(hero: true),
          OsFailed<MyHr>(failure: NetworkFailure()) => RqErrorState.offline(
              title: l.offlineStateTitle,
              message: l.offlineStateBody,
              retryLabel: l.retry,
              onRetry: context.read<MyHrCubit>().load,
            ),
          OsFailed<MyHr>(:final Failure failure) => RqErrorState(
              title: l.myHrError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: context.read<MyHrCubit>().load,
            ),
          OsLoaded<MyHr>(:final MyHr data, :final bool busy) => data.profile == null
              ? RqEmptyState(icon: Icons.badge_outlined, title: l.myHrEmptyTitle, message: l.myHrEmptyBody)
              : _body(context, l, data, data.profile!, busy),
        },
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, MyHr data, EmployeeProfile p, bool busy) {
    const SizedBox gap = SizedBox(height: AppSpacing.xl);
    final String job = <String?>[p.jobTitle, p.department].nonNulls.where((String s) => s.isNotEmpty).join(' · ');
    Widget row(IconData icon, Color color, String title, String value) =>
        RqListRow(leading: RqIconTile(icon: icon, color: color), title: title, subtitle: value);
    return RqRefresh(
      onRefresh: context.read<MyHrCubit>().load,
      child: ListView(
        padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
        children: <Widget>[
          RqCard(
            child: Row(children: <Widget>[
              RqAvatar(name: p.fullName, size: 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(isolateText(p.fullName), style: AppTextStyles.title),
                  if (job.isNotEmpty) Text(job, style: AppTextStyles.caption),
                  Text(isolateText(p.email), style: AppTextStyles.caption),
                  Text(isolateText(p.employeeCode), style: AppTextStyles.caption),
                ]),
              ),
            ]),
          ),
          gap,
          RqGroup(title: l.myHrWork, children: <Widget>[
            row(
              Icons.schedule_rounded,
              AppColors.brandTeal,
              p.shiftName ?? l.empShift,
              p.shiftStart == null ? l.myHrNoShift : '\u2066${p.shiftStart} – ${p.shiftEnd}\u2069',
            ),
            row(Icons.beach_access_outlined, AppColors.brandBlue, l.empFieldAnnualLeave,
                l.myHrDaysLeft(formatNumber(p.annualLeaveDays))),
            row(Icons.healing_outlined, AppColors.warning, l.empFieldSickLeave,
                l.myHrDaysLeft(formatNumber(p.sickLeaveDays))),
          ]),
          gap,
          RqGroup(title: l.myHrDocuments, children: <Widget>[
            if (data.documents.isEmpty) _Quiet(l.empNoDocuments),
            for (final HrDocument d in data.documents)
              RqListRow(
                leading: const RqIconTile(icon: Icons.description_outlined, color: AppColors.brandBlue),
                title: isolateText(d.title),
                subtitle: '${_kind(l, d.category)} · ${formatDate(d.createdAt)}',
                onTap: busy ? null : () => _open(context, d.id),
              ),
          ]),
          gap,
          RqGroup(title: l.myHrGoals, children: <Widget>[
            if (data.goals.every((HrGoal g) => g.status == 'cancelled')) _Quiet(l.empNoGoals),
            for (final HrGoal g in data.goals)
              if (g.status != 'cancelled') _Goal(g, busy: busy, key: ValueKey<String>(g.id)),
          ]),
        ],
      ),
    );
  }

  static String _kind(AppLocalizations l, String category) => switch (category) {
        'contract' => l.empDocContract,
        'id' => l.empDocId,
        'certificate' => l.empDocCertificate,
        _ => l.empDocOther,
      };
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      );
}

/// A goal; its owner drags the progress.
class _Goal extends StatefulWidget {
  const _Goal(this.goal, {required this.busy, super.key});
  final HrGoal goal;
  final bool busy;

  @override
  State<_Goal> createState() => _GoalState();
}

class _GoalState extends State<_Goal> {
  late double _value = widget.goal.progress.toDouble();

  @override
  void didUpdateWidget(_Goal old) {
    super.didUpdateWidget(old);
    if (old.goal.progress != widget.goal.progress) _value = widget.goal.progress.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final HrGoal g = widget.goal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(child: Text(isolateText(g.title), style: AppTextStyles.bodyStrong)),
          const SizedBox(width: AppSpacing.sm),
          Text(formatPercent(_value.round()), style: AppTextStyles.bodyStrong),
        ]),
        if (g.description case final String s) Text(isolateText(s), style: AppTextStyles.caption),
        if (g.dueDate case final DateTime d)
          Text(AppLocalizations.of(context)!.invDueOn(formatDate(d)), style: AppTextStyles.caption),
        Slider(
          value: _value.clamp(0, 100),
          max: 100,
          divisions: 20,
          activeColor: AppColors.positive,
          semanticFormatterCallback: formatPercent,
          onChanged: widget.busy ? null : (double v) => setState(() => _value = v),
          onChangeEnd: widget.busy ? null : (double v) => context.read<MyHrCubit>().setProgress(g.id, v.round()),
        ),
      ]),
    );
  }
}
