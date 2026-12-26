import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart' show WorkTask;
import '../../../workspace/presentation/cubit/workspace_cubits.dart'
    show OsState, OsLoading, OsLoaded, OsFailed;
import '../../domain/entities/task.dart';
import '../../domain/entities/task_group.dart';
import '../cubit/tasks_list_cubit.dart';
import '../widgets/create_task_sheet.dart';
import '../widgets/task_labels.dart';
import '../widgets/workload_strip.dart';

/// The list an employee uses to decide what to do next, and a manager uses to
/// see what is late and who has too much. A main tab for employees, a pushed
/// page for managers. Main action: add a task (people who may write).
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<TasksListCubit>(
        create: (_) => getIt<TasksListCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => LiveRefresh(
            routes: const <String>{'tasks', 'projects'},
            onNews: () => ctx.read<TasksListCubit>().load(quiet: true),
            child: const _TasksView(),
          ),
        ),
      );

  @visibleForTesting
  static Widget buildForTest({required TasksListCubit cubit}) =>
      BlocProvider<TasksListCubit>.value(value: cubit, child: const _TasksView());
}

class _TasksView extends StatefulWidget {
  const _TasksView();
  @override
  State<_TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<_TasksView> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _projectId;
  bool _doneOpen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<WorkTask> _filter(List<WorkTask> tasks, List<TaskProject> projects) {
    final String q = _query.trim().toLowerCase();
    String? projectName;
    if (_projectId != null) {
      for (final TaskProject p in projects) {
        if (p.id == _projectId) projectName = p.name;
      }
    }
    return tasks.where((WorkTask t) {
      if (projectName != null && t.projectName != projectName) return false;
      if (q.isNotEmpty && !t.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: canPop
          ? RqAppBar(title: l.tasksTitle, actions: const <Widget>[_CreateAction(onBar: true)])
          : RqBrandBar(title: l.tasksTitle, action: const _CreateAction(onBar: false)),
      body: BlocConsumer<TasksListCubit, OsState<TasksData>>(
        listener: (BuildContext ctx, OsState<TasksData> s) {
          if (s case OsLoaded<TasksData>(:final Failure actionError?)) {
            AppSnackbar.error(ctx, failureText(l, actionError));
          }
        },
        builder: (BuildContext ctx, OsState<TasksData> s) => switch (s) {
          OsLoading<TasksData>() => const _Skeleton(),
          OsFailed<TasksData>(:final Failure failure) => RqErrorState(
              title: l.tasksLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => ctx.read<TasksListCubit>().load(),
            ),
          OsLoaded<TasksData>(:final TasksData data, :final bool busy) =>
            _loaded(ctx, l, data, busy),
        },
      ),
    );
  }

  Widget _loaded(BuildContext ctx, AppLocalizations l, TasksData data, bool busy) {
    final TasksListCubit cubit = ctx.read<TasksListCubit>();
    final bool manager = data.access.isManager;
    final List<WorkTask> filtered = _filter(data.tasks, data.projects);
    final Map<TaskGroup, List<WorkTask>> groups = groupTasks(filtered, DateTime.now());
    final Map<String, String> names = <String, String>{
      for (final WorkloadMember m in data.workload?.members ?? const <WorkloadMember>[])
        if (m.name.isNotEmpty) m.userId: m.name,
    };

    return RqRefresh(
      onRefresh: () => cubit.load(quiet: true),
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(ctx)),
        children: <Widget>[
          if (manager) ...<Widget>[
            RqSegmented(
              segments: <String>[l.tasksMine, l.tasksTeam],
              index: cubit.mine ? 0 : 1,
              onChanged: (int i) => cubit.setMine(i == 0),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          RqSearchField(
            controller: _search,
            hint: l.tasksSearchHint,
            onChanged: (String v) => setState(() => _query = v),
            onClear: () => setState(() => _query = ''),
          ),
          if (data.projects.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    child: RqChip(
                      label: l.tasksAllProjects,
                      selected: _projectId == null,
                      onTap: () => setState(() => _projectId = null),
                    ),
                  ),
                  for (final TaskProject p in data.projects)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                      child: RqChip(
                        label: p.name,
                        selected: _projectId == p.id,
                        onTap: () => setState(() => _projectId = _projectId == p.id ? null : p.id),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (!cubit.mine && data.workload != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            WorkloadStrip(workload: data.workload!),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxxl),
              child: RqEmptyState(
                icon: Icons.task_alt_rounded,
                title: l.tasksEmptyTitle,
                message: cubit.mine ? l.tasksEmptyMineBody : l.tasksEmptyTeamBody,
              ),
            )
          else
            for (final MapEntry<TaskGroup, List<WorkTask>> e in groups.entries)
              _Group(
                group: e.key,
                tasks: e.value,
                manager: !cubit.mine,
                names: names,
                busy: busy,
                collapsed: e.key == TaskGroup.done && !_doneOpen,
                onToggle: e.key == TaskGroup.done ? () => setState(() => _doneOpen = !_doneOpen) : null,
                onFinish: (WorkTask t) => _finish(ctx, cubit, t),
              ),
        ],
      ),
    );
  }

  Future<void> _finish(BuildContext ctx, TasksListCubit cubit, WorkTask t) async {
    final AppLocalizations l = AppLocalizations.of(ctx)!;
    final String previous = t.status;
    final bool done = t.isDone;
    final bool ok = await cubit.setStatus(t.id, done ? 'todo' : 'done');
    if (!ok || !ctx.mounted || done) return;
    // Finished: offer Undo, which calls the server to restore the old status.
    ScaffoldMessenger.of(ctx)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l.tasksFinished),
        action: SnackBarAction(
          label: l.tasksUndo,
          onPressed: () => cubit.setStatus(t.id, previous),
        ),
      ));
  }
}

/// The create button, shown only to people who may write to tasks and only
/// once the page has loaded (so we know their access).
class _CreateAction extends StatelessWidget {
  const _CreateAction({required this.onBar});
  final bool onBar;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocBuilder<TasksListCubit, OsState<TasksData>>(
      builder: (BuildContext ctx, OsState<TasksData> s) {
        if (s is! OsLoaded<TasksData> || !s.data.access.canWrite('tasks')) {
          return const SizedBox.shrink();
        }
        void open() => showCreateTaskSheet(ctx, ctx.read<TasksListCubit>(), s.data);
        return RqIconChip(
          tooltip: l.tasksNewTask,
          onTap: open,
          child: const Icon(Icons.add_rounded),
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.group,
    required this.tasks,
    required this.manager,
    required this.names,
    required this.busy,
    required this.collapsed,
    required this.onToggle,
    required this.onFinish,
  });
  final TaskGroup group;
  final List<WorkTask> tasks;
  final bool manager;
  final Map<String, String> names;
  final bool busy;
  final bool collapsed;
  final VoidCallback? onToggle;
  final ValueChanged<WorkTask> onFinish;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool late = group == TaskGroup.late;
    final Color headColor = late ? AppColors.warning : Theme.of(context).textTheme.bodySmall!.color!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(children: <Widget>[
              Text(taskGroupText(l, group),
                  style: AppTextStyles.bodyStrong.copyWith(color: headColor, fontWeight: FontWeight.w700)),
              const SizedBox(width: AppSpacing.sm),
              Text('${tasks.length}',
                  style: AppTextStyles.caption.copyWith(color: headColor.withValues(alpha: .6))),
              if (onToggle != null) ...<Widget>[
                const Spacer(),
                Icon(collapsed ? Icons.expand_more_rounded : Icons.expand_less_rounded,
                    size: 20, color: headColor),
              ],
            ]),
          ),
        ),
        if (!collapsed)
          for (final WorkTask t in tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _TaskRow(task: t, manager: manager, names: names, busy: busy, onFinish: () => onFinish(t)),
            ),
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.manager,
    required this.names,
    required this.busy,
    required this.onFinish,
  });
  final WorkTask task;
  final bool manager;
  final Map<String, String> names;
  final bool busy;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool late = !task.isDone &&
        task.dueDate != null &&
        DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day)
            .isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
    final Color dueColor = late ? AppColors.warning : Theme.of(context).textTheme.bodySmall!.color!;
    final String? assigneeName = manager && task.assigneeId != null ? names[task.assigneeId] : null;
    final List<String> meta = <String>[
      if (task.projectName != null) isolateText(task.projectName!),
      if (task.dueDate != null) formatDayMonth(task.dueDate!),
    ];

    final Widget card = RqCard(
      onTap: () => context.push('/tasks/${task.id}'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(children: <Widget>[
        Semantics(
          button: true,
          label: task.isDone ? l.taskStatusDone : l.tasksAddAction,
          child: InkResponse(
            onTap: busy ? null : onFinish,
            radius: 24,
            child: Icon(
              task.isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: task.isDone ? AppColors.positive : Theme.of(context).dividerColor,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                decoration: task.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
            if (meta.isNotEmpty) ...<Widget>[
              const SizedBox(height: 2),
              Text(meta.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: dueColor)),
            ],
          ]),
        ),
        const SizedBox(width: AppSpacing.sm),
        PriorityDot(task.priority),
        if (assigneeName != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          RqAvatar(name: assigneeName, size: 28),
        ],
      ]),
    );

    // Swipe to finish an open task; a done task is not dismissible.
    if (task.isDone) return card;
    return Dismissible(
      key: ValueKey<String>('task-${task.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        onFinish();
        return false; // the quiet reload moves it into Done; never remove optimistically
      },
      background: _SwipeBackground(label: l.taskStatusDone),
      secondaryBackground: _SwipeBackground(label: l.taskStatusDone, end: true),
      child: card,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.label, this.end = false});
  final String label;
  final bool end;
  @override
  Widget build(BuildContext context) => Container(
        alignment: end ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.positive.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          const Icon(Icons.check_circle_rounded, color: AppColors.positive, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.positive)),
        ]),
      );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const <Widget>[
          RqSkeleton(height: 48, radius: AppRadius.input),
          SizedBox(height: AppSpacing.md),
          RqSkeleton(height: 44, radius: AppRadius.input),
          SizedBox(height: AppSpacing.xl),
          RqSkeleton(height: 72, radius: AppRadius.card),
          SizedBox(height: AppSpacing.sm),
          RqSkeleton(height: 72, radius: AppRadius.card),
          SizedBox(height: AppSpacing.sm),
          RqSkeleton(height: 72, radius: AppRadius.card),
        ],
      );
}
