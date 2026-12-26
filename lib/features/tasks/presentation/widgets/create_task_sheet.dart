import 'package:flutter/material.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/cubit/workspace_cubits.dart' show OsLoaded, OsState;
import '../../domain/entities/task.dart';
import '../cubit/tasks_list_cubit.dart';
import 'task_labels.dart';

/// Create a task: title, details, assignee (managers), project, due, priority.
/// Only shown to people who may write. Non-managers can create only for
/// themselves, so the assignee field is hidden for them.
Future<void> showCreateTaskSheet(BuildContext context, TasksListCubit cubit, TasksData data) => RqSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context)!.tasksNewTask,
      builder: (_) => _CreateTaskForm(cubit: cubit, data: data),
    );

class _CreateTaskForm extends StatefulWidget {
  const _CreateTaskForm({required this.cubit, required this.data});
  final TasksListCubit cubit;
  final TasksData data;

  @override
  State<_CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<_CreateTaskForm> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _details = TextEditingController();
  String _priority = 'medium';
  String? _projectId;
  String? _assigneeId; // null → the caller
  DateTime? _due;
  bool _submitting = false;
  Failure? _error; // shown here: the page's message would be behind the sheet

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final String details = _details.text.trim();
    final bool ok = await widget.cubit.create((
      title: _title.text.trim(),
      description: details.isEmpty ? null : details,
      priority: _priority,
      projectId: _projectId,
      assigneeUserId: _assigneeId,
      dueDate: _due,
    ));
    if (!mounted) return;
    if (ok) {
      Navigator.of(context, rootNavigator: true).pop();
    } else {
      final OsState<TasksData> now = widget.cubit.state;
      setState(() {
        _submitting = false;
        _error = now is OsLoaded<TasksData> ? now.actionError : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          RqField(controller: _title, label: l.tasksTitleHint, textInputAction: TextInputAction.next),
          const SizedBox(height: AppSpacing.md),
          RqField(controller: _details, label: l.tasksDetailsLabel, maxLines: 3),
          const SizedBox(height: AppSpacing.md),
          RqSelect<String>(
            label: l.tasksPriorityLabel,
            value: _priority,
            onChanged: (String v) => setState(() => _priority = v),
            options: <RqSelectOption<String>>[
              for (final String p in kTaskPriorities)
                RqSelectOption<String>(value: p, label: taskPriorityText(l, p)),
            ],
          ),
          if (widget.data.projects.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            RqSelect<String?>(
              label: l.tasksProjectLabel,
              value: _projectId,
              onChanged: (String? v) => setState(() => _projectId = v),
              options: <RqSelectOption<String?>>[
                RqSelectOption<String?>(value: null, label: l.tasksNoProject),
                for (final p in widget.data.projects) RqSelectOption<String?>(value: p.id, label: p.name),
              ],
            ),
          ],
          if (widget.data.access.isManager && _members(widget.data).isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            RqSelect<String?>(
              label: l.tasksAssigneeLabel,
              value: _assigneeId,
              onChanged: (String? v) => setState(() => _assigneeId = v),
              options: <RqSelectOption<String?>>[
                RqSelectOption<String?>(value: null, label: l.tasksAssignMe),
                for (final (String id, String name) in _members(widget.data))
                  RqSelectOption<String?>(value: id, label: name),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          RqDatePicker(
            label: l.tasksDueLabel,
            valueLabel: _due == null ? null : formatDate(_due!),
            initialDate: _due,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 730)),
            doneLabel: l.taskSave,
            onChanged: (DateTime d) => setState(() => _due = d),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_error case final Failure error) ...<Widget>[
            Text(failureText(l, error), style: AppTextStyles.caption.copyWith(color: AppColors.negative)),
            const SizedBox(height: AppSpacing.sm),
          ],
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _title,
            builder: (_, TextEditingValue v, __) => RqButton.primary(
              label: l.tasksAddAction,
              loading: _submitting,
              onPressed: v.text.trim().isEmpty || _submitting ? null : _submit,
            ),
          ),
        ],
      );
  }
}

/// Team members known from the workload feed (userId, name).
List<(String, String)> _members(TasksData data) => <(String, String)>[
      for (final WorkloadMember m in data.workload?.members ?? const <WorkloadMember>[])
        if (m.name.isNotEmpty) (m.userId, m.name),
    ];
