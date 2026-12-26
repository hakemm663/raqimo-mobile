import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/shell/rq_brand_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/pressable_card.dart';
import '../../../attendance/presentation/pages/attendance_page.dart';
import '../../../deliveries/presentation/pages/deliveries_page.dart';
import '../../../tasks/presentation/pages/tasks_page.dart';
import '../../../team/presentation/pages/team_page.dart';
import '../../domain/entities/workspace_entities.dart';
import '../cubit/workspace_cubits.dart';

// ── Small helpers (presentation only) ─────────────────────────────────────────
bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String tr(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

const Map<String, List<String>> _labels = <String, List<String>>{
  'contract': <String>['Contract', 'عقد'],
  'id': <String>['ID', 'هوية'],
  'certificate': <String>['Certificate', 'شهادة'],
  'todo': <String>['To do', 'للتنفيذ'],
  'in_progress': <String>['In progress', 'قيد التنفيذ'],
  'review': <String>['Review', 'مراجعة'],
  'done': <String>['Done', 'منجز'],
  'blocked': <String>['Blocked', 'متوقف'],
  'backlog': <String>['Backlog', 'مؤجل'],
  'pending': <String>['Pending', 'معلّق'],
  'assigned': <String>['Assigned', 'مُسند'],
  'picked_up': <String>['Picked up', 'تم الاستلام'],
  'in_transit': <String>['On the way', 'في الطريق'],
  'delivered': <String>['Delivered', 'تم التسليم'],
  'failed': <String>['Failed', 'تعذّر'],
  'cancelled': <String>['Cancelled', 'ملغي'],
  'approved': <String>['Approved', 'موافق عليها'],
  'rejected': <String>['Rejected', 'مرفوضة'],
  'annual': <String>['Annual', 'سنوية'],
  'sick': <String>['Sick', 'مرضية'],
  'unpaid': <String>['Unpaid', 'بدون أجر'],
  'other': <String>['Other', 'أخرى'],
  'owner': <String>['Owner', 'المالك'],
  'admin': <String>['Admin', 'مدير'],
  'accountant': <String>['Accountant', 'محاسب'],
  'viewer': <String>['Viewer', 'مشاهد'],
  'sales': <String>['Sales', 'مبيعات'],
  'courier': <String>['Courier', 'مندوب توصيل'],
  'staff': <String>['Staff', 'موظف'],
  'low': <String>['Low', 'منخفضة'],
  'medium': <String>['Medium', 'متوسطة'],
  'high': <String>['High', 'عالية'],
  'urgent': <String>['Urgent', 'عاجلة'],
};
String label(BuildContext c, String key) => _labels[key]?[_ar(c) ? 1 : 0] ?? key;

String _fail(BuildContext c, Failure f) =>
    mapFailureToMessage(f, fallback: tr(c, 'Something went wrong. Please try again.', 'حدث خطأ. حاول مرة أخرى.'));
String _d(BuildContext c, DateTime? d) => d == null ? '—' : MaterialLocalizations.of(c).formatShortMonthDay(d);

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.color);
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: color.withValues(alpha: .35))),
        child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

/// Page frame: space background, transparent app bar, standard states.
class _Frame<T> extends StatelessWidget {
  const _Frame(
      {required this.title, required this.state, required this.onRetry, required this.builder, this.fab, this.actions});
  final String title;
  final OsState<T> state;
  final VoidCallback onRetry;
  final Widget Function(T data, bool busy) builder;
  final Widget? fab;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) {
    final OsState<T> s = state;
    return Scaffold(
      // A main tab for employees, a pushed page for the owner.
      appBar: Navigator.of(context).canPop()
          ? RqAppBar(title: title, actions: <Widget>[...?actions, if (s is OsLoaded<T> && fab != null) fab!])
          : RqBrandBar(title: title, action: s is OsLoaded<T> ? fab : null),
      body: switch (s) {
        OsLoading<T>() => const RqSkeletonPage(),
        OsFailed<T>(:final Failure failure) => _ErrorState(message: _fail(context, failure), onRetry: onRetry),
        OsLoaded<T>(:final T data, :final bool busy) =>
          RqRefresh(onRefresh: () async => onRetry(), child: builder(data, busy)),
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            const Icon(Icons.cloud_off_rounded, size: 40),
            const SizedBox(height: 12),
            Text(tr(context, "We couldn't load this", 'تعذّر تحميل البيانات'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(tr(context, 'Try again', 'إعادة المحاولة'))),
          ]),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty(this.icon, this.title, [this.body]);
  final IconData icon;
  final String title;
  final String? body;
  @override
  Widget build(BuildContext context) => ListView(physics: const AlwaysScrollableScrollPhysics(), children: <Widget>[
        const SizedBox(height: 80),
        Icon(icon, size: 44, color: AppColors.info),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        if (body != null)
          Padding(
              padding: const EdgeInsets.fromLTRB(32, 6, 32, 0),
              child: Text(body!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall)),
      ]);
}

void _listenErrors<T>(BuildContext context, OsState<T> s) {
  if (s is OsLoaded<T> && s.actionError != null) AppSnackbar.error(context, _fail(context, s.actionError!));
}

// ── Work hub: the role-shaped home for employees (and "today" for owners) ─────
class WorkHubPage extends StatelessWidget {
  const WorkHubPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider<WorkspaceCubit>(
        create: (_) => getIt<WorkspaceCubit>()..load(),
        child: BlocBuilder<WorkspaceCubit, OsState<WorkspaceSnapshot>>(
          builder: (context, s) => _Frame<WorkspaceSnapshot>(
            title: tr(context, 'My day', 'يومي'),
            state: s,
            onRetry: () => context.read<WorkspaceCubit>().load(),
            builder: (snap, _) => WorkHubBody(snapshot: snap),
          ),
        ),
      );
}

/// Counters + shortcuts. Also embedded at the top of Home for employees.
class WorkHubBody extends StatelessWidget {
  const WorkHubBody({super.key, required this.snapshot, this.shrinkWrap = false});
  final WorkspaceSnapshot snapshot;
  final bool shrinkWrap;
  @override
  Widget build(BuildContext context) {
    final WorkspaceAccess a = snapshot.access;
    final TodayCounters t = snapshot.today;
    void push(Widget p) => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => p));
    final List<(IconData, String, int?, Widget, bool)> tiles = <(IconData, String, int?, Widget, bool)>[
      (
        Icons.check_circle_outline,
        tr(context, 'My tasks', 'مهامي'),
        t['myOpenTasks'],
        const TasksPage(),
        a.can('tasks')
      ),
      (
        Icons.local_shipping_outlined,
        a.role == WorkRole.courier ? tr(context, 'My deliveries', 'توصيلاتي') : tr(context, 'Deliveries', 'التوصيل'),
        t['activeDeliveries'],
        DeliveriesPage(mine: a.role == WorkRole.courier),
        a.can('deliveries')
      ),
      (
        Icons.schedule_outlined,
        tr(context, 'Attendance & leave', 'الحضور والإجازات'),
        a.isManager ? t['pendingLeave'] : null,
        AttendancePage(manager: a.isManager),
        a.can('attendance')
      ),
      (Icons.group_outlined, tr(context, 'Team', 'الفريق'), null, const TeamPage(), a.isManager),
      (
        Icons.badge_outlined,
        tr(context, 'My HR', 'شؤوني'),
        null,
        const MyHrPage(),
        a.can('attendance') && !a.isManager
      ),
    ];
    return ListView(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 8, 16, pageBottomPadding(context)),
      children: <Widget>[
        Text('${a.businessName ?? ''} · ${label(context, a.role.name)}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.info, letterSpacing: 1.2)),
        const SizedBox(height: 4),
        Text(
            a.displayName != null
                ? tr(context, 'Hi ${a.displayName!.split(' ').first}', 'أهلًا ${a.displayName!.split(' ').first}')
                : tr(context, 'Your day', 'يومك'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        if ((t['myOverdueTasks'] ?? 0) > 0)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Badge(tr(context, '${t['myOverdueTasks']} overdue task(s)', '${t['myOverdueTasks']} مهمة متأخرة'),
                  AppColors.negative)),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: <Widget>[
            for (final (IconData icon, String title, int? count, Widget page, bool show) in tiles)
              if (show)
                PressableCard(
                  onTap: () => push(page),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Icon(icon, color: AppColors.info),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                          if (count != null)
                            Text('$count',
                                style:
                                    Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                          Text(title,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        ]),
                      ]),
                ),
          ],
        ),
      ],
    );
  }
}

// ── My HR (employee): profile, leave balance, shift, documents, goals ─────────
class MyHrPage extends StatelessWidget {
  const MyHrPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider<MyHrCubit>(
        create: (_) => getIt<MyHrCubit>()..load(),
        child: BlocConsumer<MyHrCubit, OsState<MyHr>>(
          listener: _listenErrors,
          builder: (context, s) {
            final MyHrCubit cubit = context.read<MyHrCubit>();
            return _Frame<MyHr>(
              title: tr(context, 'My HR', 'شؤوني'),
              state: s,
              onRetry: cubit.load,
              builder: (data, busy) {
                final EmployeeProfile? p = data.profile;
                if (p == null) {
                  return _Empty(
                      Icons.badge_outlined,
                      tr(context, "Your employee profile isn't set up yet", 'لم يتم إعداد ملفك الوظيفي بعد'),
                      tr(context, 'Ask your manager to add you in Team & HRMS.',
                          'اطلب من مديرك إضافتك في الفريق والموارد البشرية.'));
                }
                String fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
                return ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, pageBottomPadding(context)), children: <Widget>[
                  PressableCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text(p.employeeCode,
                          style: const TextStyle(color: AppColors.info, fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(p.fullName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      Text(
                          <String?>[p.jobTitle, p.department]
                              .whereType<String>()
                              .where((x) => x.isNotEmpty)
                              .join(' · '),
                          style: const TextStyle(color: AppColors.darkTextSecondary)),
                      const SizedBox(height: 10),
                      Text(p.email, style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
                      if (p.phone != null && p.phone!.isNotEmpty)
                        Text(p.phone!, style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Row(children: <Widget>[
                    Expanded(child: _Stat(tr(context, 'Annual leave', 'إجازة سنوية'), fmt(p.annualLeaveDays))),
                    const SizedBox(width: 12),
                    Expanded(child: _Stat(tr(context, 'Sick leave', 'إجازة مرضية'), fmt(p.sickLeaveDays))),
                  ]),
                  const SizedBox(height: 12),
                  PressableCard(
                    child: Row(children: <Widget>[
                      const Icon(Icons.schedule_outlined, color: AppColors.info),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.shiftName == null
                              ? tr(context, 'No shift assigned yet', 'لا توجد وردية بعد')
                              : '${p.shiftName} · ${p.shiftStart}–${p.shiftEnd}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Text(tr(context, 'Contract & documents', 'العقد والمستندات'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (data.documents.isEmpty)
                    Text(tr(context, 'No documents shared with you yet.', 'لا توجد مستندات بعد.'),
                        style: const TextStyle(color: AppColors.darkTextSecondary)),
                  for (final HrDocument d in data.documents)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PressableCard(
                        onTap: busy ? null : () => _open(context, cubit, d.id),
                        child: Row(children: <Widget>[
                          const Icon(Icons.description_outlined, color: AppColors.info),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                              Text(d.title,
                                  style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                              Text('${label(context, d.category)} · ${_d(context, d.createdAt)}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
                            ]),
                          ),
                          const Icon(Icons.open_in_new, size: 18, color: AppColors.darkTextSecondary),
                        ]),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(tr(context, 'My goals', 'أهدافي'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (data.goals.isEmpty)
                    Text(tr(context, 'No goals yet.', 'لا توجد أهداف بعد.'),
                        style: const TextStyle(color: AppColors.darkTextSecondary)),
                  for (final HrGoal g in data.goals.where((g) => g.status != 'cancelled'))
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _GoalCard(goal: g, busy: busy, onSet: (v) => cubit.setProgress(g.id, v))),
                ]);
              },
            );
          },
        ),
      );

  Future<void> _open(BuildContext context, MyHrCubit cubit, String id) async {
    final String? url = await cubit.documentUrl(id);
    if (url == null) return;
    final bool ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      AppSnackbar.error(context, tr(context, 'Could not open the document.', 'تعذّر فتح المستند.'));
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.title, this.value);
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => PressableCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        ]),
      );
}

class _GoalCard extends StatefulWidget {
  const _GoalCard({required this.goal, required this.busy, required this.onSet});
  final HrGoal goal;
  final bool busy;
  final Future<bool> Function(int) onSet;
  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> {
  late double _v = widget.goal.progress.toDouble();

  @override
  void didUpdateWidget(_GoalCard old) {
    super.didUpdateWidget(old);
    if (old.goal.progress != widget.goal.progress) _v = widget.goal.progress.toDouble();
  }

  @override
  Widget build(BuildContext context) => PressableCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[
            Expanded(child: Text(widget.goal.title, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text('${_v.round()}%', style: const TextStyle(color: AppColors.positive, fontWeight: FontWeight.w800)),
          ]),
          if (widget.goal.description != null)
            Text(widget.goal.description!, style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
          if (widget.goal.dueDate != null)
            Text('${tr(context, 'Due', 'الموعد')} ${_d(context, widget.goal.dueDate)}',
                style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary)),
          Slider(
            value: _v,
            max: 100,
            divisions: 20,
            label: '${_v.round()}%',
            onChanged: widget.busy ? null : (v) => setState(() => _v = v),
            onChangeEnd: widget.busy ? null : (v) => widget.onSet(v.round()),
          ),
        ]),
      );
}
