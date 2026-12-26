import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../team/presentation/widgets/workplace_map_card.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart';
import '../widgets/attendance_day_card.dart';
import '../widgets/clock_in_flow.dart';
import '../widgets/attendance_day_details.dart';
import '../widgets/leave_section.dart';
import '../widgets/week_hours_card.dart';

/// My day, my week and leave. [manager] adds approve and decline to the team's requests.
class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key, this.manager = false});
  final bool manager;

  @override
  Widget build(BuildContext context) => BlocProvider<AttendanceCubit>(
        create: (_) => getIt<AttendanceCubit>()..load(),
        child: _AttendanceView(manager: manager, map: const WorkplaceMapCard()),
      );

  @visibleForTesting
  static Widget buildForTest({required AttendanceCubit attendanceCubit, bool manager = false}) =>
      BlocProvider<AttendanceCubit>.value(value: attendanceCubit, child: _AttendanceView(manager: manager));
}

class _AttendanceView extends StatefulWidget {
  const _AttendanceView({required this.manager, this.map});
  final bool manager;

  /// The workplace map; it hides itself when there is nothing to show.
  final Widget? map;

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // The day may have changed on the web or another phone meanwhile.
    _life = AppLifecycleListener(
        onResume: () => unawaited(context.read<AttendanceCubit>().load(quiet: true)));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      // A main tab for employees, a pushed page for managers.
      appBar: Navigator.of(context).canPop()
          ? RqAppBar(title: l.attendancePageTitle)
          : RqBrandBar(title: l.navAttendance),
      body: BlocConsumer<AttendanceCubit, OsState<AttendanceData>>(
        listener: (BuildContext ctx, OsState<AttendanceData> s) {
          // The day card asks instead.
          if (canClockInOffSite(s)) return;
          if (s case OsLoaded<AttendanceData>(:final Failure actionError?)) {
            AppSnackbar.error(ctx, failureText(l, actionError));
          }
        },
        builder: (BuildContext ctx, OsState<AttendanceData> s) => switch (s) {
          OsLoading<AttendanceData>() => const _Skeleton(),
          OsFailed<AttendanceData>(:final Failure failure) => RqErrorState(
              title: l.empHomeLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => ctx.read<AttendanceCubit>().load(),
            ),
          OsLoaded<AttendanceData>(:final AttendanceData data, :final bool busy) => RqRefresh(
              onRefresh: () => ctx.read<AttendanceCubit>().load(quiet: true),
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(ctx)),
                children: <Widget>[
                  AttendanceDayCard(day: data.today, busy: busy),
                  const SizedBox(height: AppSpacing.xl),
                  AttendanceDayDetails(day: data.today),
                  if (widget.map case final Widget map) ...<Widget>[map, const SizedBox(height: AppSpacing.xl)],
                  if (data.week case final week? when week.isNotEmpty) ...<Widget>[
                    WeekHoursCard(days: week),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  LeaveSection(leave: data.leave, manager: widget.manager, busy: busy),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l.attPrivacy,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                        color: Theme.of(ctx).brightness == Brightness.dark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary),
                  ),
                ],
              ),
            ),
        },
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const <Widget>[
          RqSkeleton(height: 260, radius: AppRadius.card),
          SizedBox(height: AppSpacing.xl),
          Row(children: <Widget>[
            Expanded(child: RqSkeleton(height: 96, radius: AppRadius.card)),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: RqSkeleton(height: 96, radius: AppRadius.card)),
          ]),
          SizedBox(height: AppSpacing.xl),
          RqSkeleton(height: 170, radius: AppRadius.card),
        ],
      );
}
