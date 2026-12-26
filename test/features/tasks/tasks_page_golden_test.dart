// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failure_text.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/tasks/domain/entities/task.dart';
import 'package:raqimo/features/tasks/domain/entities/task_comment.dart';
import 'package:raqimo/features/tasks/domain/repositories/task_comment_repository.dart';
import 'package:raqimo/features/tasks/domain/usecases/task_comment_usecases.dart';
import 'package:raqimo/features/tasks/presentation/cubit/task_comment_cubit.dart';
import 'package:raqimo/features/tasks/presentation/cubit/task_detail_cubit.dart';
import 'package:raqimo/features/tasks/presentation/pages/task_detail_page.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart' show OsLoaded;
import 'package:raqimo/features/tasks/domain/repositories/work_task_repository.dart';
import 'package:raqimo/features/tasks/domain/usecases/work_task_usecases.dart';
import 'package:raqimo/features/tasks/presentation/cubit/tasks_list_cubit.dart';
import 'package:raqimo/features/tasks/presentation/pages/tasks_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

DateTime _day(int offset) {
  final DateTime n = DateTime.now();
  return DateTime(n.year, n.month, n.day).add(Duration(days: offset));
}

WorkTask _t(String id, String title,
        {String status = 'todo', String priority = 'medium', DateTime? due, String? project, String? assignee}) =>
    WorkTask(
        id: id,
        title: title,
        status: status,
        priority: priority,
        dueDate: due,
        projectName: project,
        assigneeId: assignee);

final List<WorkTask> _tasks = <WorkTask>[
  _t('1', 'Call the late supplier', priority: 'urgent', due: _day(-2), project: 'Launch', assignee: 'u1'),
  _t('2', 'Pack the morning orders', status: 'in_progress', due: _day(0), project: 'Launch', assignee: 'u2'),
  _t('3', 'Count the stock', due: _day(2), assignee: 'u1'),
  _t('4', 'Plan next quarter', priority: 'low', due: _day(40), assignee: 'u2'),
  _t('5', 'Nameless reminder', assignee: 'u1'),
  _t('6', 'Ship the newsletter', status: 'done', due: _day(-1), assignee: 'u2'),
];

const Workload _workload = Workload(
  unassigned: 2,
  members: <WorkloadMember>[
    WorkloadMember(
        userId: 'u1',
        name: 'Mona Khaled',
        active: 6,
        overdue: 2,
        dueThisWeek: 3,
        onLeaveToday: false,
        estimatedHoursThisWeek: 14),
    WorkloadMember(userId: 'u2', name: 'Omar Said', active: 3, overdue: 0, dueThisWeek: 2, onLeaveToday: true),
  ],
);

WorkspaceAccess _access({required bool manager}) => WorkspaceAccess(
      role: manager ? WorkRole.owner : WorkRole.staff,
      businessName: 'Raqimo',
      displayName: 'Test',
      modules: const <String>{'tasks'},
      writable: const <String>{'tasks'},
    );

final TaskDetail _detail = TaskDetail(
  id: '1',
  title: 'Call the late supplier',
  status: 'in_progress',
  priority: 'urgent',
  description: 'Ask for a new date and write it here.',
  dueDate: _day(-2),
  projectName: 'Launch',
  assigneeId: 'u1',
  subtasks: const <TaskLink>[
    TaskLink(id: 's1', title: 'Find the order number', status: 'done'),
    TaskLink(id: 's2', title: 'Agree on a new date', status: 'todo'),
  ],
  blockedBy: const <TaskLink>[TaskLink(id: 'b1', title: 'Pay the first half', status: 'todo')],
);

class _FakeComments implements TaskCommentRepository {
  @override
  Future<Either<Failure, List<TaskComment>>> comments(String taskId) async => right(<TaskComment>[
        TaskComment(
            id: 'c1', body: 'They promised Sunday.', authorId: 'u1', authorName: 'Mona Khaled', createdAt: _day(-1)),
      ]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

(TaskDetailCubit, TaskCommentCubit) _detailCubits(_FakeTaskRepo r) {
  final _FakeComments c = _FakeComments();
  return (
    TaskDetailCubit(GetWorkspaceAccess(_FakeWsRepo(_access(manager: true))), GetTaskDetail(r), GetTaskAttachments(r),
        GetWorkload(r), UpdateWorkTask(r), DeleteWorkTask(r), GetTaskAttachmentUrl(r),
        currentUserId: 'u1'),
    TaskCommentCubit(GetTaskComments(c), AddTaskComment(c), UpdateTaskComment(c), DeleteTaskComment(c)),
  );
}

/// The brand bar reads only the unread count; this inbox answers nothing else.
class _FakeInbox implements NotificationsRepository, WorkspaceRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

Widget _withInbox(Widget child) {
  final _FakeInbox r = _FakeInbox();
  return BlocProvider<NotificationsCubit>(
    create: (_) => NotificationsCubit(
        GetNotifications(r),
        MarkNotificationRead(r),
        MarkAllNotificationsRead(r),
        RegisterPushDevice(r),
        UnregisterPushDevice(r),
        WatchPushes(r),
        WatchLiveNotifications(r),
        SetLiveNotifications(r),
        GetWorkspaceAccess(r),
        RequestPushPermission(r)),
    child: child,
  );
}

class _FakeWsRepo implements WorkspaceRepository {
  _FakeWsRepo(this._access);
  final WorkspaceAccess _access;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(_access);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeTaskRepo implements WorkTaskRepository {
  _FakeTaskRepo({this.workloadData, this.offline = false, this.refuse});
  bool offline;
  Failure? refuse;
  String? createdTitle, asked;
  final Workload? workloadData;
  int updates = 0;
  String? lastStatus;

  @override
  Future<Either<Failure, List<WorkTask>>> tasks({required bool mine}) async =>
      offline ? left(const NetworkFailure()) : right(_tasks);
  @override
  Future<Either<Failure, TaskDetail>> task(String id) async {
    asked = id;
    return offline ? left(const NetworkFailure()) : right(_detail);
  }

  @override
  Future<Either<Failure, List<TaskAttachment>>> attachments(String taskId) async => right(<TaskAttachment>[
        TaskAttachment(id: 'f1', fileName: 'quote.pdf', contentType: 'application/pdf', createdAt: _day(-1)),
      ]);
  @override
  Future<Either<Failure, TaskDetail>> create(
      {required String title,
      String? description,
      String? priority,
      String? projectId,
      String? assigneeUserId,
      DateTime? dueDate}) async {
    if (refuse != null) return left(refuse!);
    createdTitle = title;
    return right(_detail);
  }

  @override
  Future<Either<Failure, List<TaskProject>>> projects() async =>
      right(const <TaskProject>[TaskProject(id: 'p1', name: 'Launch')]);
  @override
  Future<Either<Failure, Workload>> workload() async =>
      workloadData == null ? left(const CacheFailure()) : right(workloadData!);
  @override
  Future<Either<Failure, TaskDetail>> update(String id,
      {String? title,
      String? description,
      String? status,
      String? priority,
      String? projectId,
      String? assigneeUserId,
      DateTime? dueDate}) async {
    updates++;
    lastStatus = status;
    return right(TaskDetail(id: id, title: 't', status: status ?? 'todo', priority: 'medium'));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

TasksListCubit _cubit(WorkspaceAccess access, {Workload? workload, _FakeTaskRepo? repo, _FakeTaskRepo? saved}) {
  final _FakeTaskRepo tasks = repo ?? _FakeTaskRepo(workloadData: workload);
  final _FakeWsRepo ws = _FakeWsRepo(access);
  return TasksListCubit(
    GetWorkspaceAccess(ws),
    GetWorkTasks(tasks),
    GetTaskProjects(tasks),
    GetWorkload(tasks),
    CreateWorkTask(tasks),
    UpdateWorkTask(tasks),
    savedAccess: saved == null ? null : GetWorkspaceAccess(ws),
    savedTasks: saved == null ? null : GetWorkTasks(saved),
  );
}

Future<void> _pump(WidgetTester tester,
    {required Widget page, ThemeMode mode = ThemeMode.dark, Locale locale = const Locale('en')}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2
    ..padding = const FakeViewPadding(top: 100, bottom: 68)
    ..viewPadding = const FakeViewPadding(top: 100, bottom: 68);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: _withInbox(page),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    print('Saved: $dir/$name.png');
  });
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(File(f).readAsBytes().then((List<int> b) => ByteData.sublistView(b as Uint8List)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load('Plus Jakarta Sans', w.map((String x) => 'assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo', w.map((String x) => 'assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('tasks_team_dark_en (manager, Team view with workload)', (WidgetTester tester) async {
    final TasksListCubit cubit = _cubit(_access(manager: true), workload: _workload)..mine = false;
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TasksPage.buildForTest(cubit: cubit));
    expect(tester.takeException(), isNull);
    await _save(tester, 'tasks_team_dark_en');
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 300));
    await _save(tester, 'tasks_team_dark_en_low');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tasks_mine_light_ar (employee, Mine view)', (WidgetTester tester) async {
    final TasksListCubit cubit = _cubit(_access(manager: false));
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TasksPage.buildForTest(cubit: cubit), mode: ThemeMode.light, locale: const Locale('ar'));
    expect(tester.takeException(), isNull);
    await _save(tester, 'tasks_mine_light_ar');
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 300));
    await _save(tester, 'tasks_mine_light_ar_low');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping the check finishes a task on the server', (WidgetTester tester) async {
    final _FakeTaskRepo repo = _FakeTaskRepo();
    final TasksListCubit cubit = _cubit(_access(manager: false), repo: repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TasksPage.buildForTest(cubit: cubit));
    await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.updates, greaterThanOrEqualTo(1));
    expect(repo.lastStatus, 'done');
    await tester.pumpWidget(const SizedBox());
  });

  test('offline, the list saved on the device stays on screen', () async {
    final TasksListCubit cubit =
        _cubit(_access(manager: false), repo: _FakeTaskRepo(offline: true), saved: _FakeTaskRepo());
    await cubit.load();
    final Object s = cubit.state;
    expect(s, isA<OsLoaded<TasksData>>());
    expect((s as OsLoaded<TasksData>).data.tasks, hasLength(_tasks.length));
    expect(s.actionError, isA<NetworkFailure>());
    await cubit.close();
  });

  testWidgets('new task: typing a title enables Add, a refusal shows in the sheet, success closes it',
      (WidgetTester tester) async {
    final _FakeTaskRepo repo = _FakeTaskRepo(workloadData: _workload, refuse: const NetworkFailure());
    final TasksListCubit cubit = _cubit(_access(manager: true), repo: repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TasksPage.buildForTest(cubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.byTooltip(l.tasksNewTask));
    await tester.pumpAndSettle();
    await _save(tester, 'task_new_dark_en');
    expect(find.text(l.tasksAssigneeLabel), findsWidgets, reason: 'a manager picks a person from Mine too');
    await tester.enterText(find.byType(EditableText).at(1), 'Count the till');
    await tester.pump();
    final Finder add = find.widgetWithText(RqButton, l.tasksAddAction);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text(failureText(l, const NetworkFailure())), findsWidgets);
    repo.refuse = null;
    await tester.tap(add);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(repo.createdTitle, 'Count the till');
    expect(add, findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('task detail: retry asks for the same task again', (WidgetTester tester) async {
    final _FakeTaskRepo repo = _FakeTaskRepo(workloadData: _workload, offline: true);
    final (TaskDetailCubit detail, TaskCommentCubit comments) = _detailCubits(repo);
    addTearDown(detail.close);
    addTearDown(comments.close);
    await detail.load('1');
    await comments.load('1');
    await _pump(tester,
        page: TaskDetailPage.buildForTest(detail: detail, comments: comments),
        mode: ThemeMode.light,
        locale: const Locale('ar'));
    repo
      ..offline = false
      ..asked = null;
    await tester.tap(find.text(lookupAppLocalizations(const Locale('ar')).retry));
    await tester.pumpAndSettle();
    expect(repo.asked, '1');
    expect(find.text('Call the late supplier'), findsOneWidget);
    await _save(tester, 'task_detail_light_ar');
    await tester.drag(find.byType(ListView).first, const Offset(0, -520));
    await tester.pumpAndSettle();
    await _save(tester, 'task_detail_light_ar_low');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no overflow at 320px with large text', (WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(320, 760) * 2
      ..padding = const FakeViewPadding(top: 80, bottom: 48)
      ..viewPadding = const FakeViewPadding(top: 80, bottom: 48);
    addTearDown(tester.view.reset);
    final TasksListCubit cubit = _cubit(_access(manager: true), workload: _workload)..mine = false;
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(320, 760), textScaler: TextScaler.linear(1.5)),
        child: _withInbox(TasksPage.buildForTest(cubit: cubit)),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
