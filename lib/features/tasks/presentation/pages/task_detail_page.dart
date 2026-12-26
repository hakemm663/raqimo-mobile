import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart'
    show OsState, OsLoading, OsLoaded, OsFailed;
import '../../domain/entities/task.dart';
import '../cubit/task_comment_cubit.dart';
import '../cubit/task_detail_cubit.dart';
import '../widgets/task_comments_section.dart';
import '../widgets/task_labels.dart';

/// One task in full: change its status, due date, priority, assignee and
/// description; read its checklist, what blocks it, its files and comments.
/// Edit and delete are offered only to people allowed to make the change.
class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage(this.taskId, {super.key});
  final String taskId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<TaskDetailCubit>(create: (_) => getIt<TaskDetailCubit>()..load(taskId)),
          BlocProvider<TaskCommentCubit>(create: (_) => getIt<TaskCommentCubit>()..load(taskId)),
        ],
        child: const _DetailView(),
      );

  @visibleForTesting
  static Widget buildForTest({required TaskDetailCubit detail, required TaskCommentCubit comments}) =>
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<TaskDetailCubit>.value(value: detail),
          BlocProvider<TaskCommentCubit>.value(value: comments),
        ],
        child: const _DetailView(),
      );
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(
        title: l.taskTitle,
        actions: <Widget>[
          BlocBuilder<TaskDetailCubit, OsState<TaskDetailData>>(
            builder: (BuildContext ctx, OsState<TaskDetailData> s) {
              if (s is! OsLoaded<TaskDetailData>) return const SizedBox.shrink();
              final TaskDetailData d = s.data;
              return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                if (d.access.canWrite('tasks'))
                  RqIconChip(
                    tooltip: l.taskEdit,
                    onTap: () => _editTitle(ctx, d.task),
                    child: const Icon(Icons.edit_outlined),
                  ),
                if (d.access.isManager)
                  RqIconChip(
                    tooltip: l.taskDelete,
                    onTap: () => _delete(ctx),
                    child: const Icon(Icons.delete_outline_rounded, color: AppColors.negative),
                  ),
              ]);
            },
          ),
        ],
      ),
      body: BlocConsumer<TaskDetailCubit, OsState<TaskDetailData>>(
        listener: (BuildContext ctx, OsState<TaskDetailData> s) {
          if (s case OsLoaded<TaskDetailData>(:final Failure actionError?)) {
            AppSnackbar.error(ctx, failureText(l, actionError));
          }
        },
        builder: (BuildContext ctx, OsState<TaskDetailData> s) => switch (s) {
          OsLoading<TaskDetailData>() => const RqSkeletonPage(hero: true),
          OsFailed<TaskDetailData>(:final Failure failure) => RqErrorState(
              title: l.taskLoadError,
              message: failureText(l, failure),
              retryLabel: l.retry,
              onRetry: () => ctx.read<TaskDetailCubit>().retry(),
            ),
          OsLoaded<TaskDetailData>(:final TaskDetailData data, :final bool busy) =>
            _body(ctx, l, data, busy),
        },
      ),
    );
  }

  Widget _body(BuildContext ctx, AppLocalizations l, TaskDetailData d, bool busy) {
    final TaskDetail t = d.task;
    final bool write = d.access.canWrite('tasks');
    final String? assignee = t.assigneeId == null
        ? null
        : <String, String>{
            for (final WorkloadMember m in d.workload?.members ?? const <WorkloadMember>[])
              if (m.name.isNotEmpty) m.userId: m.name,
          }[t.assigneeId];
    final String? currentUserId = ctx.read<TaskDetailCubit>().currentUserId;

    return RqRefresh(
      onRefresh: () => ctx.read<TaskDetailCubit>().load(t.id, quiet: true),
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, pageBottomPadding(ctx)),
        children: <Widget>[
          Text(t.title, style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InkWell(
              onTap: write && !busy ? () => _pickStatus(ctx, t) : null,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: RqStatusBadge(label: taskStatusText(l, t.status), tone: taskStatusTone(t.status)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RqCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(children: <Widget>[
              _FieldRow(
                icon: Icons.event_outlined,
                label: l.tasksDueLabel,
                value: t.dueDate == null ? l.taskNoDue : formatDate(t.dueDate!),
                valueColor: _overdue(t) ? AppColors.warning : null,
                onTap: write && !busy ? () => _pickDue(ctx, t) : null,
              ),
              const Divider(height: 1),
              _FieldRow(
                icon: Icons.flag_outlined,
                label: l.tasksPriorityLabel,
                value: taskPriorityText(l, t.priority),
                onTap: write && !busy ? () => _pickPriority(ctx, t) : null,
              ),
              const Divider(height: 1),
              _FieldRow(
                icon: Icons.person_outline_rounded,
                label: l.tasksAssigneeLabel,
                value: assignee == null ? l.taskUnassigned : isolateText(assignee),
                onTap: d.access.isManager && (d.workload?.members.isNotEmpty ?? false) && !busy
                    ? () => _pickAssignee(ctx, t, d)
                    : null,
              ),
              if (t.projectName != null) ...<Widget>[
                const Divider(height: 1),
                _FieldRow(
                  icon: Icons.folder_outlined,
                  label: l.tasksProjectLabel,
                  value: isolateText(t.projectName!),
                ),
              ],
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l.taskDescriptionLabel, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          Text(
            t.description ?? l.taskNoDescription,
            style: AppTextStyles.body.copyWith(
                color: t.description == null ? _secondary(ctx) : null),
          ),
          if (t.checklist case final ({int done, int total}) c) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Row(children: <Widget>[
              Text(l.taskChecklistTitle, style: AppTextStyles.title),
              const SizedBox(width: AppSpacing.sm),
              Text(checklistText(l, c), style: AppTextStyles.caption.copyWith(color: _secondary(ctx))),
            ]),
            const SizedBox(height: AppSpacing.xs),
            for (final TaskLink s in t.subtasks) _LinkRow(link: s, done: s.isDone),
          ],
          if (t.blockedBy.isNotEmpty) _links(ctx, l.taskBlockedBy, t.blockedBy),
          if (t.blocking.isNotEmpty) _links(ctx, l.taskBlocking, t.blocking),
          if (t.related.isNotEmpty) _links(ctx, l.taskRelated, t.related),
          if (d.attachments.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(l.taskAttachments, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.xs),
            for (final TaskAttachment a in d.attachments)
              _AttachmentRow(attachment: a, busy: busy),
          ],
          const SizedBox(height: AppSpacing.xl),
          TaskCommentsSection(currentUserId: currentUserId),
        ],
      ),
    );
  }

  Widget _links(BuildContext ctx, String title, List<TaskLink> links) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          for (final TaskLink t in links) _LinkRow(link: t, done: t.isDone),
        ],
      );

  bool _overdue(TaskDetail t) =>
      !t.isClosed &&
      t.dueDate != null &&
      DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day)
          .isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));

  Color _secondary(BuildContext ctx) => Theme.of(ctx).brightness == Brightness.dark
      ? AppColors.darkTextSecondary
      : AppColors.lightTextSecondary;

  // ── Actions ────────────────────────────────────────────────────────────────
  Future<void> _pickStatus(BuildContext context, TaskDetail t) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final String? picked = await _pickOne<String>(
      context,
      title: l.taskStatusLabel,
      options: kTaskStatuses,
      selected: t.status,
      label: (String s) => taskStatusText(l, s),
    );
    if (picked != null && picked != t.status) await cubit.update(status: picked);
  }

  Future<void> _pickPriority(BuildContext context, TaskDetail t) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final String? picked = await _pickOne<String>(
      context,
      title: l.tasksPriorityLabel,
      options: kTaskPriorities,
      selected: t.priority,
      label: (String p) => taskPriorityText(l, p),
    );
    if (picked != null && picked != t.priority) await cubit.update(priority: picked);
  }

  Future<void> _pickAssignee(BuildContext context, TaskDetail t, TaskDetailData d) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final List<WorkloadMember> members =
        (d.workload?.members ?? const <WorkloadMember>[]).where((WorkloadMember m) => m.name.isNotEmpty).toList();
    final String? picked = await _pickOne<String>(
      context,
      title: l.tasksAssigneeLabel,
      options: members.map((WorkloadMember m) => m.userId).toList(),
      selected: t.assigneeId,
      label: (String id) => members.firstWhere((WorkloadMember m) => m.userId == id).name,
    );
    if (picked != null && picked != t.assigneeId) await cubit.update(assigneeUserId: picked);
  }

  Future<void> _pickDue(BuildContext context, TaskDetail t) async {
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: t.dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) await cubit.update(dueDate: picked);
  }

  Future<void> _editTitle(BuildContext context, TaskDetail t) async {
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final ({String title, String details})? edited = await RqSheet.show<({String title, String details})>(
      context: context,
      title: AppLocalizations.of(context)!.taskEditTitle,
      builder: (_) => _EditTaskForm(task: t),
    );
    if (edited != null) await cubit.update(title: edited.title, description: edited.details);
  }

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TaskDetailCubit cubit = context.read<TaskDetailCubit>();
    final bool? go = await RqDialog.confirm(
      context: context,
      title: l.taskDeleteConfirmTitle,
      message: l.taskDeleteConfirmBody,
      confirmLabel: l.taskDelete,
      destructive: true,
    );
    if (go != true) return;
    final bool ok = await cubit.delete();
    if (ok && context.mounted) {
      AppSnackbar.success(context, l.taskDeleted);
      context.pop();
    }
  }
}

Future<T?> _pickOne<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required T? selected,
  required String Function(T) label,
}) =>
    RqSheet.show<T>(
      context: context,
      title: title,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final T o in options)
            RqListRow(
              title: label(o),
              showChevron: false,
              trailing: o == selected
                  ? const Icon(Icons.check_rounded, color: AppColors.info)
                  : null,
              onTap: () => Navigator.of(ctx, rootNavigator: true).pop(o),
            ),
        ],
      ),
    );

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.valueColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final Color secondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(children: <Widget>[
          Icon(icon, size: 20, color: secondary),
          const SizedBox(width: AppSpacing.md),
          Text(label, style: AppTextStyles.body.copyWith(color: secondary)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600, color: valueColor)),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Keeps its place when there is nothing to change, so the values line up.
          onTap == null
              ? const SizedBox(width: 18)
              : Icon(Icons.chevron_right_rounded, size: 18, color: secondary),
        ]),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.link, required this.done});
  final TaskLink link;
  final bool done;
  @override
  Widget build(BuildContext context) => RqListRow(
        title: link.title,
        leading: Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 20,
          color: done ? AppColors.positive : Theme.of(context).dividerColor,
        ),
        onTap: () => context.push('/tasks/${link.id}'),
      );
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({required this.attachment, required this.busy});
  final TaskAttachment attachment;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqListRow(
      title: isolateText(attachment.fileName),
      subtitle: formatDate(attachment.createdAt),
      leading: const Icon(Icons.attach_file_rounded, size: 20, color: AppColors.info),
      trailingText: l.taskOpenFile,
      showChevron: false,
      onTap: busy ? null : () => _open(context),
    );
  }

  Future<void> _open(BuildContext context) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String? url = await context.read<TaskDetailCubit>().attachmentUrl(attachment.id);
    if (url == null || !context.mounted) return;
    final bool ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) AppSnackbar.error(context, l.taskFileError);
  }
}

class _EditTaskForm extends StatefulWidget {
  const _EditTaskForm({required this.task});
  final TaskDetail task;

  @override
  State<_EditTaskForm> createState() => _EditTaskFormState();
}

class _EditTaskFormState extends State<_EditTaskForm> {
  late final TextEditingController _title = TextEditingController(text: widget.task.title);
  late final TextEditingController _details = TextEditingController(text: widget.task.description ?? '');

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        RqField(controller: _title, label: l.tasksTitleHint),
        const SizedBox(height: AppSpacing.md),
        RqField(controller: _details, label: l.tasksDetailsLabel, maxLines: 4),
        const SizedBox(height: AppSpacing.lg),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _title,
          builder: (_, TextEditingValue v, __) => RqButton.primary(
            label: l.taskSave,
            onPressed: v.text.trim().isEmpty
                ? null
                : () => Navigator.of(context, rootNavigator: true)
                    .pop((title: _title.text.trim(), details: _details.text.trim())),
          ),
        ),
      ],
    );
  }
}
