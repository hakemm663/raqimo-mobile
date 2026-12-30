import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/employee.dart';
import '../cubit/employee_cubit.dart';
import '../cubit/employee_state.dart';
import '../widgets/employee_attendance_tab.dart';
import '../widgets/employee_documents_tab.dart';
import '../widgets/employee_edit_sheet.dart';
import '../widgets/employee_goals_tab.dart';
import '../widgets/employee_header.dart';
import '../widgets/employee_leave_tab.dart';
import '../widgets/employee_payslips_tab.dart';
import '../widgets/employee_reviews_tab.dart';
import '../widgets/employee_section.dart';
import '../widgets/employee_tasks_tab.dart';
import '../widgets/employee_today_card.dart';

/// A manager opens one teammate from the team list to see how they are doing
/// and to contact or manage them.
class EmployeePage extends StatelessWidget {
  const EmployeePage(this.employeeId, {super.key});
  final String employeeId;

  @override
  Widget build(BuildContext context) => BlocProvider<EmployeeCubit>(
        create: (_) => getIt<EmployeeCubit>(param1: employeeId)..load(),
        child: const _EmployeeView(),
      );

  @visibleForTesting
  static Widget buildForTest({required EmployeeCubit cubit}) =>
      BlocProvider<EmployeeCubit>.value(value: cubit, child: const _EmployeeView());
}

class _EmployeeView extends StatefulWidget {
  const _EmployeeView();

  @override
  State<_EmployeeView> createState() => _EmployeeViewState();
}

class _EmployeeViewState extends State<_EmployeeView> {
  EmployeeTab _tab = EmployeeTab.attendance;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return BlocConsumer<EmployeeCubit, EmployeePageState>(
      listener: (BuildContext ctx, EmployeePageState s) {
        if (s case EmployeePageReady(data: EmployeeData(:final Failure actionError?))) {
          AppSnackbar.error(ctx, failureText(l, actionError));
        }
      },
      builder: (BuildContext ctx, EmployeePageState s) => Scaffold(
        appBar: _bar(ctx, l, s is EmployeePageReady ? s.data : null),
        body: switch (s) {
          EmployeePageLoading() => const EmployeeHeaderSkeleton(),
          EmployeePageFailed(:final Failure failure) => RqErrorState(
              title: l.empLoadError,
              message: failureText(l, failure),
              offline: failure is NetworkFailure,
              retryLabel: l.retry,
              onRetry: () => ctx.read<EmployeeCubit>().load(),
            ),
          EmployeePageReady(:final EmployeeData data) => _ready(ctx, l, data),
        },
      ),
    );
  }

  Widget _ready(BuildContext context, AppLocalizations l, EmployeeData data) {
    final Employee e = data.employee;
    return _scroll(context, <Widget>[
      EmployeeHeader(employee: e),
      if (e.isArchived) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        EmployeeNotice(text: l.empArchivedNotice, color: AppColors.warning),
      ],
      const SizedBox(height: AppSpacing.lg),
      EmployeeContactRow(employee: e),
      const SizedBox(height: AppSpacing.xl),
      EmployeeTodayCard(attendance: data.attendance),
      const SizedBox(height: AppSpacing.lg),
      EmployeeWeekCard(attendance: data.attendance),
      const SizedBox(height: AppSpacing.xl),
      RqTabs(
        tabs: <String>[
          l.empTabAttendance,
          l.empTabLeave,
          l.empTabTasks,
          l.empTabDocuments,
          l.empTabGoals,
          l.empTabReviews,
          l.empTabPayslips,
        ],
        index: _tab.index,
        scrollable: true,
        onChanged: (int i) {
          setState(() => _tab = EmployeeTab.values[i]);
          context.read<EmployeeCubit>().openTab(EmployeeTab.values[i]);
        },
      ),
      const SizedBox(height: AppSpacing.lg),
      _tabBody(data),
    ]);
  }

  Widget _tabBody(EmployeeData data) => switch (_tab) {
        EmployeeTab.attendance => EmployeeAttendanceTab(section: data.attendance),
        EmployeeTab.leave => EmployeeLeaveTab(employee: data.employee, section: data.leave, busy: data.busy),
        EmployeeTab.tasks => EmployeeTasksTab(section: data.tasks),
        EmployeeTab.documents => EmployeeDocumentsTab(section: data.documents, canAdd: !data.employee.isArchived),
        EmployeeTab.goals => EmployeeGoalsTab(section: data.goals),
        EmployeeTab.reviews => EmployeeReviewsTab(section: data.reviews, canAdd: !data.employee.isArchived),
        EmployeeTab.payslips => EmployeePayslipsTab(section: data.payslips),
      };

  Widget _scroll(BuildContext context, List<Widget> children) => RqRefresh(
        onRefresh: () => context.read<EmployeeCubit>().refresh(_tab),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, pageBottomPadding(context)),
          children: children,
        ),
      );

  PreferredSizeWidget _bar(BuildContext context, AppLocalizations l, EmployeeData? data) {
    final List<Widget> actions = <Widget>[];
    if (data != null) {
      final EmployeeCubit cubit = context.read<EmployeeCubit>();
      final Employee e = data.employee;
      if (!e.isArchived) {
        actions.add(RqIconChip(
          tooltip: l.edit,
          onTap: data.busy ? null : () => _edit(context, cubit, e),
          child: const Icon(Icons.edit_outlined),
        ));
      }
      actions.add(RqIconChip(
        tooltip: e.isArchived ? l.empRestore : l.empArchive,
        onTap: data.busy ? null : () => _archiveOrRestore(context, cubit, l, e),
        child: Icon(e.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined),
      ));
    }
    return RqAppBar(title: data?.employee.fullName ?? '', actions: actions.isEmpty ? null : actions);
  }

  Future<void> _edit(BuildContext context, EmployeeCubit cubit, Employee e) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final EmployeeFields? fields = await showEmployeeEditSheet(context, e, cubit.shifts);
    if (fields == null || !context.mounted) return;
    final bool ok = await cubit.save(fields);
    if (ok && context.mounted) AppSnackbar.success(context, l.empSaved);
  }

  Future<void> _archiveOrRestore(BuildContext context, EmployeeCubit cubit, AppLocalizations l, Employee e) async {
    if (e.isArchived) {
      final bool ok = await cubit.restore();
      if (ok && context.mounted) AppSnackbar.success(context, l.empRestoreDone);
      return;
    }
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.empArchive,
      message: l.empArchiveConfirm,
      confirmLabel: l.empArchive,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (yes != true || !context.mounted) return;
    final bool ok = await cubit.archive();
    if (ok && context.mounted) AppSnackbar.success(context, l.empArchiveDone);
  }
}
