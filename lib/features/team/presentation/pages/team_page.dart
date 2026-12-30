import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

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
import '../../../attendance/presentation/leave_label.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/presentation/role_label.dart';
import '../../domain/entities/team_location.dart';
import '../cubit/team_board_cubit.dart';
import '../widgets/team_map.dart';

/// Who is working, on leave, late or away, and where people are. Owners/admins
/// open it to see the team now and to add an employee. Data: GET /hr/overview,
/// GET /hr/team-locations and the workplace geofence.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<TeamBoardCubit>(
        create: (_) => getIt<TeamBoardCubit>()..load(),
        child: const _TeamView(),
      );

  @visibleForTesting
  static Widget buildForTest({required TeamBoardCubit cubit}) =>
      BlocProvider<TeamBoardCubit>.value(value: cubit, child: const _TeamView());
}

class _TeamView extends StatefulWidget {
  const _TeamView();
  @override
  State<_TeamView> createState() => _TeamViewState();
}

class _TeamViewState extends State<_TeamView> {
  late final AppLifecycleListener _life;
  late final TeamBoardCubit _cubit;
  TeamState? _filter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _cubit = context.read<TeamBoardCubit>();
    _cubit.startPolling();
    _life = AppLifecycleListener(
      onResume: _cubit.startPolling,
      onPause: _cubit.stopPolling,
    );
  }

  @override
  void dispose() {
    _life.dispose();
    _cubit.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: Navigator.of(context).canPop() ? RqAppBar(title: l.teamTitle) : RqBrandBar(title: l.teamTitle),
      body: BlocConsumer<TeamBoardCubit, TeamBoardState>(
        listener: (BuildContext ctx, TeamBoardState s) {
          if (s case TeamBoardLoaded(:final Failure actionError?)) {
            AppSnackbar.error(ctx, failureText(l, actionError));
          }
        },
        builder: (BuildContext ctx, TeamBoardState s) => switch (s) {
          TeamBoardLoading() => const _Skeleton(),
          TeamBoardFailed(:final Failure failure) => RqErrorState(
              title: l.empHomeLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => ctx.read<TeamBoardCubit>().load(),
            ),
          TeamBoardLoaded(:final TeamBoard data, :final bool busy) => RqRefresh(
              onRefresh: () => ctx.read<TeamBoardCubit>().load(quiet: true),
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(ctx)),
                children: <Widget>[
                  _NowSummary(
                    overview: data.overview,
                    selected: _filter,
                    onSelect: (TeamState? st) => setState(() => _filter = st),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RqButton.primary(
                    label: l.teamAddEmployee,
                    onPressed: busy ? null : () => _openAddEmployee(ctx),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RqCard(
                    padding: EdgeInsets.zero,
                    child: RqListRow(
                      leading: const RqIconTile(icon: Icons.schedule_rounded, color: AppColors.brandTeal),
                      title: l.shiftsTitle,
                      subtitle: l.shiftsRowHint,
                      onTap: () => ctx.push('/team/shifts'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _MapSection(board: data),
                  const SizedBox(height: AppSpacing.xl),
                  _PeopleList(
                    overview: data.overview,
                    filter: _filter,
                    query: _query,
                    onQuery: (String q) => setState(() => _query = q),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _LeaveInbox(leave: data.pendingLeave, busy: busy),
                ],
              ),
            ),
        },
      ),
    );
  }

  Future<void> _openAddEmployee(BuildContext context) async {
    final TeamBoardCubit cubit = context.read<TeamBoardCubit>();
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? added = await RqSheet.show<bool>(
      context: context,
      title: l.teamAddEmployee,
      builder: (BuildContext ctx) => _AddEmployeeForm(cubit: cubit),
    );
    if ((added ?? false) && context.mounted) {
      AppSnackbar.success(context, l.teamAddSuccess);
    }
  }
}

// ── Now summary ──────────────────────────────────────────────────────────────

const List<(TeamState, RqStatusTone)> _states = <(TeamState, RqStatusTone)>[
  (TeamState.present, RqStatusTone.positive),
  (TeamState.late, RqStatusTone.warning),
  (TeamState.onLeave, RqStatusTone.info),
  (TeamState.notIn, RqStatusTone.neutral),
  (TeamState.checkedOut, RqStatusTone.neutral),
];

String _stateLabel(AppLocalizations l, TeamState s) => switch (s) {
      TeamState.present => l.teamNowWorking,
      TeamState.late => l.teamNowLate,
      TeamState.checkedOut => l.teamNowCheckedOut,
      TeamState.onLeave => l.teamNowOnLeave,
      TeamState.notIn => l.teamNowNotIn,
    };

/// The same state said of one person (Arabic has its own singular).
String _personLabel(AppLocalizations l, TeamState s) => switch (s) {
      TeamState.present => l.teamOneWorking,
      TeamState.late => l.teamOneLate,
      TeamState.checkedOut => l.teamOneLeft,
      TeamState.onLeave => l.teamNowOnLeave,
      TeamState.notIn => l.teamOneNotIn,
    };

RqStatusTone _stateTone(TeamState s) => _states.firstWhere(((TeamState, RqStatusTone) e) => e.$1 == s).$2;

class _NowSummary extends StatelessWidget {
  const _NowSummary({required this.overview, required this.selected, required this.onSelect});
  final TeamOverview overview;
  final TeamState? selected;
  final ValueChanged<TeamState?> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    // Compact filter row: cap its text growth so the pills never overflow a
    // narrow screen; the rest of the page scales fully.
    return _Compact(
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[
          RqChip(
            label: '${l.teamNowAll} · ${overview.activeEmployees}',
            selected: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final (TeamState st, RqStatusTone _) in _states)
            if (st != TeamState.checkedOut || overview.countOf(st) > 0)
              RqChip(
                label: '${_stateLabel(l, st)} · ${overview.countOf(st)}',
                selected: selected == st,
                onTap: () => onSelect(selected == st ? null : st),
              ),
        ],
      ),
    );
  }
}

/// Caps text scaling at 1.3 for small status pills and filter chips, which have
/// no room to wrap on a narrow screen. Used only around such compact controls.
class _Compact extends StatelessWidget {
  const _Compact({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scaler.scale(1.0).clamp(1.0, 1.15))),
      child: child,
    );
  }
}

// ── Map section ──────────────────────────────────────────────────────────────

class _MapSection extends StatelessWidget {
  const _MapSection({required this.board});
  final TeamBoard board;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return board.geofence.fold(
      (Failure f) => _MapError(message: failureText(l, f)),
      (CompanyGeofence? g) =>
          g == null ? _SetWorkplace(board: board) : _LiveMap(geofence: g, locations: board.locations),
    );
  }
}

class _LiveMap extends StatelessWidget {
  const _LiveMap({required this.geofence, required this.locations});
  final CompanyGeofence geofence;
  final Either<Failure, List<TeamMemberLocation>> locations;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final List<TeamMemberLocation> people = locations.getOrElse((_) => const <TeamMemberLocation>[]);
    final bool failed = locations.isLeft();
    final int inside = people.where((TeamMemberLocation p) => !p.checkedOut && p.withinGeofence != false).length;
    final int outside = people.where((TeamMemberLocation p) => !p.checkedOut && p.withinGeofence == false).length;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.teamMapTitle, style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.md),
      RepaintBoundary(
        child: RqMapCard(
          height: 200,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(builder: (_) => TeamMapPage(people: people, geofence: geofence)),
          ),
          footer: Row(children: <Widget>[
            Expanded(
              child: Text(
                failed
                    ? l.teamMapError
                    : people.isEmpty
                        ? l.teamMapEmpty
                        : '${l.teamMapInside} · $inside   ·   ${l.teamMapOutside} · $outside',
                style: AppTextStyles.caption.copyWith(color: soft),
              ),
            ),
            Icon(Icons.open_in_full_rounded, size: 18, color: soft),
          ]),
          child: TeamMap(people: people, geofence: geofence),
        ),
      ),
    ]);
  }
}

class _MapError extends StatelessWidget {
  const _MapError({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.teamMapError, style: AppTextStyles.bodyStrong),
        const SizedBox(height: AppSpacing.xs),
        Text(message, style: AppTextStyles.caption.copyWith(color: AppColors.darkTextSecondary)),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RqButton.ghost(
            label: l.retry,
            expand: false,
            onPressed: () => context.read<TeamBoardCubit>().reloadMap(),
          ),
        ),
      ]),
    );
  }
}

class _SetWorkplace extends StatefulWidget {
  const _SetWorkplace({required this.board});
  final TeamBoard board;
  @override
  State<_SetWorkplace> createState() => _SetWorkplaceState();
}

class _SetWorkplaceState extends State<_SetWorkplace> {
  int _radius = 100;
  static const List<int> _options = <int>[50, 100, 200, 300, 500, 1000];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          const RqIconTile(icon: Icons.location_on_rounded, color: AppColors.info),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(l.teamSetWorkplaceTitle, style: AppTextStyles.bodyStrong)),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(l.teamSetWorkplaceBody, style: AppTextStyles.caption.copyWith(color: soft)),
        const SizedBox(height: AppSpacing.md),
        RqSelect<int>(
          label: l.teamRadius,
          value: _radius,
          options: <RqSelectOption<int>>[
            for (final int m in _options) RqSelectOption<int>(value: m, label: l.teamRadiusMeters(m)),
          ],
          onChanged: (int? m) => setState(() => _radius = m ?? _radius),
        ),
        const SizedBox(height: AppSpacing.md),
        RqButton.secondary(
          label: l.teamUseMyLocation,
          icon: Icons.my_location_rounded,
          onPressed: () => _confirm(context, l),
        ),
      ]),
    );
  }

  Future<void> _confirm(BuildContext context, AppLocalizations l) async {
    final TeamBoardCubit cubit = context.read<TeamBoardCubit>();
    final bool? go = await RqDialog.confirm(
      context: context,
      title: l.teamSetWorkplaceTitle,
      message: l.teamSetWorkplaceConfirm(_radius),
      confirmLabel: l.teamUseMyLocation,
    );
    if (go != true || !context.mounted) return;
    final SetWorkplaceResult r = await cubit.setWorkplace(_radius);
    if (!context.mounted) return;
    if (!r.located) {
      AppSnackbar.error(context, l.teamLocationUnavailable);
    } else if (r.ok) {
      AppSnackbar.success(context, l.teamWorkplaceSaved);
    }
  }
}

// ── People list ──────────────────────────────────────────────────────────────

class _PeopleList extends StatefulWidget {
  const _PeopleList({required this.overview, required this.filter, required this.query, required this.onQuery});
  final TeamOverview overview;
  final TeamState? filter;
  final String query;
  final ValueChanged<String> onQuery;
  @override
  State<_PeopleList> createState() => _PeopleListState();
}

class _PeopleListState extends State<_PeopleList> {
  late final TextEditingController _controller = TextEditingController(text: widget.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String q = widget.query.trim().toLowerCase();
    final List<TeamDirectoryEntry> people = widget.overview.directory.where((TeamDirectoryEntry e) {
      if (widget.filter != null && e.state != widget.filter) return false;
      if (q.isEmpty) return true;
      return (e.fullName ?? '').toLowerCase().contains(q) || (e.jobTitle ?? '').toLowerCase().contains(q);
    }).toList();

    if (widget.overview.directory.isEmpty) {
      return RqEmptyState(
        icon: Icons.groups_rounded,
        title: l.teamNoPeople,
        message: l.teamNoPeopleBody,
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.teamPeopleTitle, style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.md),
      RqSearchField(
        controller: _controller,
        hint: l.teamSearchHint,
        onChanged: widget.onQuery,
        onClear: () => widget.onQuery(''),
      ),
      const SizedBox(height: AppSpacing.md),
      if (people.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(l.teamNoMatches, textAlign: TextAlign.center, style: AppTextStyles.body),
        )
      else
        RqCard(
          padding: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (int i = 0; i < people.length; i++) ...<Widget>[
              if (i > 0) const RqRowDivider(),
              _PersonRow(entry: people[i]),
            ],
          ]),
        ),
    ]);
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.entry});
  final TeamDirectoryEntry entry;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqListRow(
      leading: RqAvatar(name: entry.fullName, size: 40),
      title: isolateText(entry.label),
      subtitle: entry.jobTitle != null ? isolateText(entry.jobTitle!) : null,
      showChevron: false,
      trailing: _Compact(
        child: RqStatusBadge(label: _personLabel(l, entry.state), tone: _stateTone(entry.state)),
      ),
      onTap: () => context.push('/team/${entry.id}'),
    );
  }
}

// ── Leave inbox ──────────────────────────────────────────────────────────────

class _LeaveInbox extends StatelessWidget {
  const _LeaveInbox({required this.leave, required this.busy});
  final List<LeaveRequest> leave;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Text(l.teamLeaveTitle, style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.md),
      if (leave.isEmpty)
        Text(l.teamLeaveNone, style: AppTextStyles.body.copyWith(color: soft))
      else
        for (final LeaveRequest r in leave)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _LeaveCard(request: r, busy: busy),
          ),
    ]);
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.request, required this.busy});
  final LeaveRequest request;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TeamBoardCubit cubit = context.read<TeamBoardCubit>();
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final LeaveRequest r = request;
    final String dates = r.days == 1 ? formatDate(r.start) : '${formatDayMonth(r.start)} – ${formatDate(r.end)}';
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(r.employeeName ?? leaveKindLabel(l, r.kind)), style: AppTextStyles.bodyStrong),
              const SizedBox(height: AppSpacing.xs),
              Text(
                <String>[if (r.employeeName != null) leaveKindLabel(l, r.kind), dates, l.attDays(r.days)].join(' · '),
                style: AppTextStyles.caption.copyWith(color: soft),
              ),
              if (r.reason case final String reason when reason.isNotEmpty)
                Text(isolateText(reason), style: AppTextStyles.caption.copyWith(color: soft)),
            ]),
          ),
          const SizedBox(width: AppSpacing.sm),
          RqStatusBadge(label: l.attLeavePending, tone: RqStatusTone.warning),
        ]),
        const SizedBox(height: AppSpacing.md),
        Row(children: <Widget>[
          Expanded(
            child: RqButton.secondary(
              label: l.attendanceApprove,
              onPressed: busy ? null : () => cubit.decide(r.id, true),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: RqButton.ghost(
              label: l.attendanceReject,
              onPressed: busy ? null : () => cubit.decide(r.id, false),
            ),
          ),
        ]),
      ]),
    );
  }
}

// ── Add employee ─────────────────────────────────────────────────────────────

const List<WorkRole> _roles = <WorkRole>[
  WorkRole.staff,
  WorkRole.sales,
  WorkRole.cashier,
  WorkRole.courier,
  WorkRole.accountant,
  WorkRole.admin,
  WorkRole.viewer,
];

class _AddEmployeeForm extends StatefulWidget {
  const _AddEmployeeForm({required this.cubit});
  final TeamBoardCubit cubit;
  @override
  State<_AddEmployeeForm> createState() => _AddEmployeeFormState();
}

class _AddEmployeeFormState extends State<_AddEmployeeForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _job = TextEditingController();
  WorkRole _role = WorkRole.staff;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _job.dispose();
    super.dispose();
  }

  bool get _ready => _name.text.trim().isNotEmpty && _email.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color soft = dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
        controller: _name,
        label: l.teamAddName,
        textInputAction: TextInputAction.next,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.md),
      RqField(
        controller: _email,
        label: l.teamAddEmail,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.md),
      RqField(controller: _job, label: l.teamAddJobTitle),
      const SizedBox(height: AppSpacing.md),
      RqSelect<WorkRole>(
        label: l.teamAddRole,
        value: _role,
        options: <RqSelectOption<WorkRole>>[
          for (final WorkRole r in _roles) RqSelectOption<WorkRole>(value: r, label: roleLabel(l, r)),
        ],
        onChanged: (WorkRole? r) => setState(() => _role = r ?? _role),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(l.teamInviteNote, style: AppTextStyles.caption.copyWith(color: soft)),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
        label: l.teamAddSubmit,
        loading: _busy,
        onPressed: _ready && !_busy ? () => _submit(context) : null,
      ),
    ]);
  }

  Future<void> _submit(BuildContext context) async {
    setState(() => _busy = true);
    final bool ok = await widget.cubit.addEmployee(
      _name.text.trim(),
      _email.text.trim(),
      _role,
      _job.text.trim().isEmpty ? null : _job.text.trim(),
    );
    if (!context.mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }
}

// ── Skeleton ─────────────────────────────────────────────────────────────────

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const <Widget>[
          RqSkeleton(height: 40, radius: AppRadius.card),
          SizedBox(height: AppSpacing.lg),
          RqSkeleton(height: 52, radius: AppRadius.card),
          SizedBox(height: AppSpacing.xl),
          RqSkeleton(height: 200, radius: AppRadius.card),
          SizedBox(height: AppSpacing.xl),
          RqSkeleton(height: 180, radius: AppRadius.card),
        ],
      );
}
