import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../cubit/employee_state.dart';
import 'employee_section.dart';

/// This person's open tasks; a row opens /tasks/<id>.
class EmployeeTasksTab extends StatelessWidget {
  const EmployeeTasksTab({required this.section, super.key});
  final Section<List<WorkTask>> section;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return employeeSectionBody<WorkTask>(
      context,
      section,
      emptyText: l.empNoTasks,
      retryTab: EmployeeTab.tasks,
      isEmpty: (List<WorkTask> v) => v.isEmpty,
      content: (List<WorkTask> v) => RqCard(
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          for (final (int i, WorkTask t) in v.indexed) ...<Widget>[
            if (i > 0) const RqRowDivider(),
            _Row(task: t),
          ],
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.task});
  final WorkTask task;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final DateTime now = DateTime.now();
    final bool overdue =
        task.dueDate != null && task.dueDate!.isBefore(DateTime(now.year, now.month, now.day));
    final String? sub = task.dueDate != null
        ? (overdue ? l.statusOverdue : l.attDue(formatDate(task.dueDate!)))
        : task.projectName;
    return RqListRow(
      title: isolateText(task.title),
      subtitle: sub,
      leading: RqIconTile(
        icon: Icons.check_circle_outline_rounded,
        color: overdue ? AppColors.warning : AppColors.brandBlue,
      ),
      onTap: () => context.push('/tasks/${task.id}'),
    );
  }
}
