import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../approvals/presentation/widgets/waiting_row.dart';
import '../../../attendance/presentation/widgets/attendance_text.dart';
import '../../../attendance/presentation/widgets/clock_in_flow.dart';
import '../../../attendance/presentation/widgets/day_line.dart';
import '../../../home/presentation/widgets/owner_greeting.dart';
import '../../../home/presentation/widgets/owner_section.dart';
import '../../domain/entities/workspace_entities.dart';
import '../cubit/workspace_cubits.dart';

/// Home for employees: their shift, what is waiting for them in their role, and
/// their next tasks. The server counts only what the role may see. Everything
/// else is one tap away in the tabs and More.
class EmployeeHomePage extends StatelessWidget {
  const EmployeeHomePage({super.key, required this.snapshot});
  final WorkspaceSnapshot snapshot;

  @override
  Widget build(BuildContext context) => BlocProvider<AttendanceCubit>(
        create: (_) => getIt<AttendanceCubit>()..load(),
        child: _Body(snapshot: snapshot),
      );

  /// Test-only: build the body with injected cubits (no getIt call).
  @visibleForTesting
  static Widget buildForTest({
    required WorkspaceSnapshot snapshot,
    required AttendanceCubit attendanceCubit,
  }) =>
      BlocProvider<AttendanceCubit>.value(value: attendanceCubit, child: _Body(snapshot: snapshot));
}

class _Body extends StatelessWidget {
  const _Body({required this.snapshot});
  final WorkspaceSnapshot snapshot;

  static Future<void> _reload(BuildContext context) => Future.wait<void>(<Future<void>>[
        context.read<WorkspaceCubit>().load(quiet: true),
        context.read<AttendanceCubit>().load(quiet: true),
      ]);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool hasAttendance = snapshot.access.can('attendance');
    return Scaffold(
      appBar: const RqBrandBar(),
      body: LiveRefresh(
        routes: const <String>{'tasks', 'deliveries', 'orders', 'attendance'},
        onNews: () => _reload(context),
        child: BlocConsumer<AttendanceCubit, OsState<AttendanceData>>(
          listener: (BuildContext ctx, OsState<AttendanceData> s) {
            // Too far with another way to clock in: the flow asks instead.
            if (s case OsLoaded<AttendanceData>(:final Failure actionError?) when !canClockInOffSite(s)) {
              AppSnackbar.error(ctx, failureText(l, actionError));
            }
          },
          builder: (BuildContext ctx, OsState<AttendanceData> s) => RqRefresh(
            onRefresh: () => _reload(ctx),
            child: ListView(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, pageBottomPadding(ctx)),
              children: <Widget>[
                const OwnerGreeting(),
                const SizedBox(height: AppSpacing.lg),
                if (hasAttendance) ...<Widget>[
                  _Shift(state: s),
                  const SizedBox(height: AppSpacing.xxl),
                ],
                const WaitingRow(),
                _NeedsYou(today: snapshot.today),
                if (s case OsLoaded<AttendanceData>(:final AttendanceData data)
                    when data.today.tasks.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxl),
                  _NextTasks(tasks: data.today.tasks),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The page's one gradient card: the live shift and the next step.
class _Shift extends StatelessWidget {
  const _Shift({required this.state});
  final OsState<AttendanceData> state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return switch (state) {
      OsLoading<AttendanceData>() => const RqSkeleton(height: 172, radius: AppRadius.card),
      OsFailed<AttendanceData>(:final Failure failure) => RqCard(
          child: Row(children: <Widget>[
            Expanded(child: Text(failureText(l, failure), style: AppTextStyles.body)),
            RqButton.ghost(label: l.retry, expand: false, onPressed: () => context.read<AttendanceCubit>().load()),
          ]),
        ),
      OsLoaded<AttendanceData>(:final AttendanceData data, :final bool busy) => LiveTick(
          running: data.today.state == ShiftState.onShift && !data.today.missingClockOut,
          builder: (BuildContext context, DateTime now) => _card(context, l, data.today, busy, now),
        ),
    };
  }

  Widget _card(BuildContext context, AppLocalizations l, AttendanceToday day, bool busy, DateTime now) {
    final AttendanceCubit cubit = context.read<AttendanceCubit>();
    final AttendanceBreak? pause = day.currentBreak;
    final bool started = day.clockIn != null;
    final String? hours =
        day.shiftStart != null && day.shiftEnd != null ? localDigits('${day.shiftStart} – ${day.shiftEnd}') : null;
    final (String action, IconData icon, VoidCallback run) = pause != null
        ? (l.empHomeEndBreak, Icons.play_arrow_rounded, cubit.endBreak)
        : switch (day.state) {
            ShiftState.onShift => (l.empHomeClockOut, Icons.logout_rounded, cubit.clockOut),
            ShiftState.notStarted => (
                l.empHomeClockIn,
                Icons.login_rounded,
                () => clockInWithNotice(context, remote: day.workMode == WorkMode.remote),
              ),
            // Clocking in again is rare: it lives on the attendance page.
            // Forgot to check out: they may still be at work.
            ShiftState.done when day.missingClockOut => (
                l.attClockInAgain,
                Icons.login_rounded,
                () => clockInWithNotice(context, remote: day.workMode == WorkMode.remote),
              ),
            ShiftState.done => (l.empHomeAttendance, Icons.schedule_rounded, () => context.push('/attendance')),
          };
    return RqHeroCard(
      label: pause != null
          ? '${l.attOnBreak} · ${breakText(l, pause.kind)}'
          : switch (day.state) {
              ShiftState.onShift => l.empHomeOnShift,
              ShiftState.done => l.empHomeShiftDone,
              ShiftState.notStarted => l.empHomeNotClockedIn,
            },
      amount: started ? clockText(pause?.lengthAt(now) ?? day.workedAt(now)) : hours ?? clockText(Duration.zero),
      onTap: () => context.push('/attendance'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        if (day.missingClockOut)
          Text(l.attMissingOutToday, style: AppTextStyles.caption.copyWith(color: Colors.white))
        else if (started)
          DayLine(parts: day.partsAt(now)),
        const SizedBox(height: AppSpacing.md),
        RqButton.secondary(label: action, icon: icon, loading: busy, onPressed: busy ? null : run),
      ]),
    );
  }
}

/// One thing the server counted for this person. Null [path]: its page is not in
/// the app yet, so the row informs and does not open anything.
typedef _Need = ({String key, String title, IconData icon, Color color, String? path});

class _NeedsYou extends StatelessWidget {
  const _NeedsYou({required this.today});
  final TodayCounters today;

  static List<_Need> _all(AppLocalizations l) => <_Need>[
        (
          key: 'waitingChats',
          title: l.homeChatsWaiting,
          icon: Icons.forum_outlined,
          color: AppColors.warning,
          path: '/messages'
        ),
        (
          key: 'myOverdueTasks',
          title: l.homeOverdueTasks,
          icon: Icons.running_with_errors_rounded,
          color: AppColors.warning,
          path: '/tasks'
        ),
        (
          key: 'activeDeliveries',
          title: l.homeActiveDeliveries,
          icon: Icons.local_shipping_outlined,
          color: AppColors.brandBlue,
          path: '/deliveries'
        ),
        (
          key: 'followUpsDue',
          title: l.homeFollowUps,
          icon: Icons.phone_callback_outlined,
          color: AppColors.warning,
          path: null
        ),
        (
          key: 'ordersToFulfil',
          title: l.homeOrdersToPrepare,
          icon: Icons.shopping_bag_outlined,
          color: AppColors.brandBlue,
          path: '/orders'
        ),
        (
          key: 'openDeals',
          title: l.homeOpenDeals,
          icon: Icons.handshake_outlined,
          color: AppColors.brandTeal,
          path: null
        ),
        (
          key: 'lowStock',
          title: l.homeLowStock,
          icon: Icons.inventory_2_outlined,
          color: AppColors.warning,
          path: '/stock'
        ),
        (
          key: 'pendingLeave',
          title: l.homeLeaveToApprove,
          icon: Icons.event_available_outlined,
          color: AppColors.brandTeal,
          path: '/team'
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<_Need> waiting = <_Need>[
      for (final _Need n in _all(l))
        if ((today[n.key] ?? 0) > 0) n,
    ];
    return OwnerSection(
      title: l.homeNeedsYou,
      child: RqCard(
        // The rows bring their own side padding.
        padding:
            waiting.isEmpty ? const EdgeInsets.all(AppSpacing.lg) : const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: waiting.isEmpty
            ? Row(children: <Widget>[
                const RqIconTile(icon: Icons.check_rounded, color: AppColors.positive),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(l.homeAllClear, style: AppTextStyles.body)),
              ])
            : Column(children: <Widget>[
                for (final _Need n in waiting)
                  RqListRow(
                    leading: RqIconTile(icon: n.icon, color: n.color),
                    title: n.title,
                    trailingText: formatNumber(today[n.key]!),
                    showChevron: n.path != null,
                    onTap: n.path == null ? null : () => context.push(n.path!),
                  ),
              ]),
      ),
    );
  }
}

class _NextTasks extends StatelessWidget {
  const _NextTasks({required this.tasks});
  final List<AttendanceTask> tasks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return OwnerSection(
      title: l.homeNextTasks,
      action: RqButton.ghost(label: l.homeSeeAll, expand: false, onPressed: () => context.push('/tasks')),
      child: RqCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(children: <Widget>[
          for (final AttendanceTask t in tasks.take(3))
            RqListRow(
              leading: RqIconTile(
                icon: t.inProgress ? Icons.play_arrow_rounded : Icons.task_alt_rounded,
                color: AppColors.brandBlue,
              ),
              title: t.title,
              subtitle: t.dueDate != null
                  ? l.attDue(formatDayMonth(t.dueDate!))
                  : t.inProgress
                      ? l.attInProgress
                      : null,
              onTap: () => context.push('/tasks/${t.id}'),
            ),
        ]),
      ),
    );
  }
}
