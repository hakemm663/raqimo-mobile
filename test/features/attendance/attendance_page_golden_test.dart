// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/attendance/data/attendance_day_mapper.dart';
import 'package:raqimo/features/attendance/domain/entities/attendance_entities.dart';
import 'package:raqimo/features/attendance/domain/repositories/attendance_action_repository.dart';
import 'package:raqimo/features/attendance/domain/usecases/attendance_action_usecases.dart';
import 'package:raqimo/features/attendance/presentation/pages/attendance_page.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

DateTime _ago(int minutes) => DateTime.now().subtract(Duration(minutes: minutes));

/// The server says: on a break, started elsewhere.
final AttendanceToday _onBreak = AttendanceToday(
  state: ShiftState.onShift,
  workedMinutes: 330,
  clockIn: _ago(375),
  onSite: true,
  activeMinutes: 214,
  breaks: <AttendanceBreak>[
    AttendanceBreak(kind: BreakKind.lunch, start: _ago(180), end: _ago(150)),
    AttendanceBreak(kind: BreakKind.prayer, start: _ago(15)),
  ],
  tasksDone: 3,
  tasksOpen: 2,
  tasks: <AttendanceTask>[
    const AttendanceTask(id: 't1', title: 'Pack the morning orders', inProgress: true),
    AttendanceTask(id: 't2', title: 'Count the stock', inProgress: false, dueDate: DateTime(2027, 1, 12)),
  ],
);

final AttendanceToday _onShift = AttendanceToday(
  state: ShiftState.onShift,
  workedMinutes: 195,
  clockIn: _ago(195),
  onSite: true,
);

const AttendanceToday _notClockedIn = AttendanceToday(
  state: ShiftState.notStarted,
  workedMinutes: 0,
);

final List<LeaveRequest> _leaveRequests = <LeaveRequest>[
  LeaveRequest(
    id: 'lr1',
    userId: 'u1',
    kind: 'annual',
    start: DateTime(2027, 1, 10),
    end: DateTime(2027, 1, 14),
    status: 'pending',
    reason: 'Family trip',
    employeeName: 'Mona Khaled',
  ),
  LeaveRequest(
    id: 'lr2',
    userId: 'u2',
    kind: 'sick',
    start: DateTime(2027, 1, 7),
    end: DateTime(2027, 1, 7),
    status: 'approved',
  ),
];

class _FakeWorkspaceRepo implements WorkspaceRepository, LocationRepository {
  _FakeWorkspaceRepo(this._today, {this.refusal});

  /// What the server answers to a clock-in, when it refuses.
  final Failure? refusal;
  ({GeoPoint? at, bool? remote})? sent;
  int positionReads = 0;
  final AttendanceToday _today;

  @override
  Future<Either<Failure, AttendanceToday>> attendanceToday() async => right(_today);

  @override
  Future<Either<Failure, List<AttendanceDay>>> myAttendance(DateTime from, DateTime to) async => right(<AttendanceDay>[
        for (final (int back, int minutes) in const <(int, int)>[
          (0, 330),
          (1, 465),
          (2, 0),
          (3, 510),
          (4, 420),
          (5, 480)
        ])
          AttendanceDay(
              date: DateTime(to.year, to.month, to.day - back), workedMinutes: minutes, missingClockOut: back == 2),
      ]);

  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() async => right(_leaveRequests);

  @override
  Future<Either<Failure, Unit>> clockIn(GeoPoint? at, {bool? remote}) async {
    sent = (at: at, remote: remote);
    return refusal == null ? right(unit) : left(refusal!);
  }

  @override
  Future<Either<Failure, Unit>> clockOut() async => right(unit);

  @override
  Future<Either<Failure, Unit>> requestLeave({
    required String kind,
    required DateTime start,
    required DateTime end,
    String? reason,
  }) async =>
      right(unit);

  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve) async => right(unit);

  @override
  Future<Either<Failure, Unit>> cancelLeave(String id) async => right(unit);

  @override
  Future<GeoPoint?> current() async {
    positionReads++;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Never asked for anything: the page only reads the unread count.
class _FakeInbox implements NotificationsRepository, WorkspaceRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _FakeActionRepo implements AttendanceActionRepository {
  int ended = 0;
  @override
  Future<Either<Failure, Unit>> startBreak(BreakKind kind) async => right(unit);
  @override
  Future<Either<Failure, Unit>> endBreak() async {
    ended++;
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> ping() async => right(unit);
  @override
  Future<Either<Failure, Unit>> logAway(BreakKind kind) async => right(unit);
}

AttendanceCubit _makeCubit(AttendanceToday today) => _cubitFor(_FakeWorkspaceRepo(today));

AttendanceCubit _cubitFor(_FakeWorkspaceRepo r, [_FakeActionRepo? actions]) {
  final _FakeActionRepo a = actions ?? _FakeActionRepo();
  return AttendanceCubit(
    GetAttendanceToday(r),
    GetLeave(r),
    ClockIn(r),
    ClockOut(r),
    RequestLeave(r),
    DecideLeave(r),
    GetCurrentPosition(r),
    CancelLeave(r),
    StartBreak(a),
    EndBreak(a),
    GetMyWeek(r),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Widget page,
  ThemeMode mode = ThemeMode.dark,
  Locale locale = const Locale('en'),
}) async {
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
      home: BlocProvider<NotificationsCubit>(
        create: (_) {
          final _FakeInbox r = _FakeInbox();
          return NotificationsCubit(
              GetNotifications(r),
              MarkNotificationRead(r),
              MarkAllNotificationsRead(r),
              RegisterPushDevice(r),
              UnregisterPushDevice(r),
              WatchPushes(r),
              WatchLiveNotifications(r),
              SetLiveNotifications(r),
              GetWorkspaceAccess(r),
              RequestPushPermission(r));
        },
        child: page,
      ),
    ),
  ));
  // The clock ticks every second, so it never settles.
  await tester.pump(const Duration(milliseconds: 600));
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

  for (final (String name, AttendanceToday day, ThemeMode mode, Locale locale)
      in <(String, AttendanceToday, ThemeMode, Locale)>[
    ('attendance_dark_en', _onBreak, ThemeMode.dark, const Locale('en')),
    ('attendance_work_light_ar', _onShift, ThemeMode.light, const Locale('ar')),
    ('attendance_start_light_ar', _notClockedIn, ThemeMode.light, const Locale('ar')),
  ]) {
    testWidgets(name, (WidgetTester tester) async {
      final AttendanceCubit cubit = _makeCubit(day);
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(tester, page: AttendancePage.buildForTest(attendanceCubit: cubit), mode: mode, locale: locale);
      expect(tester.takeException(), isNull);
      await _save(tester, name);
      await tester.drag(find.byType(ListView), const Offset(0, -560));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await _save(tester, '${name}_low');
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('too far from work offers to clock in off site, with no location', (WidgetTester tester) async {
    final _FakeWorkspaceRepo repo =
        _FakeWorkspaceRepo(_notClockedIn, refusal: const ServerFailure(code: 'outside_geofence'));
    final AttendanceCubit cubit = _cubitFor(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: AttendancePage.buildForTest(attendanceCubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(l.empHomeClockIn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.empHomeClockIn).last);
    await tester.pumpAndSettle();
    expect(find.text(l.attTooFarTitle), findsOneWidget);
    await tester.tap(find.text(l.attClockInOffSite));
    await tester.pump();
    expect(repo.sent, (at: null, remote: true));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a day nobody checked out of counts no hours and can start again', (WidgetTester tester) async {
    // The server since 30 December 2026: done, but without an end.
    final AttendanceCubit cubit = _makeCubit(attendanceTodayFrom(<String, dynamic>{
      'state': 'done',
      'missingCheckOut': true,
      'workedMinutes': 0,
      'record': <String, dynamic>{'clock_in_at': '2026-12-29T07:00:00Z', 'clock_out_at': null},
    }));
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: AttendancePage.buildForTest(attendanceCubit: cubit));
    expect(find.text("You didn't check out, so these hours are not counted."), findsOneWidget);
    expect(find.text('Clock in again'), findsOneWidget);
    expect(find.text('Clock out'), findsNothing);
    expect((cubit.state as OsLoaded<AttendanceData>).data.today.workedAt(DateTime.now()), Duration.zero);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a break the server knows shows Back to work, never a new break', (WidgetTester tester) async {
    final _FakeActionRepo actions = _FakeActionRepo();
    final AttendanceCubit cubit = _cubitFor(_FakeWorkspaceRepo(_onBreak), actions);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: AttendancePage.buildForTest(attendanceCubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.attOnBreak), findsOneWidget);
    expect(find.text(l.empHomeBreakShort), findsNothing);
    await tester.tap(find.text(l.empHomeEndBreak));
    await tester.pump();
    expect(actions.ended, 1);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (Locale locale, String text) in <(Locale, String)>[
    (const Locale('en'), 'Ask your manager'),
    (const Locale('ar'), 'اطلب من مديرك'),
  ]) {
    testWidgets('off site is sent, reads no location, and a refusal is readable ($locale)',
        (WidgetTester tester) async {
      final _FakeWorkspaceRepo repo =
          _FakeWorkspaceRepo(_notClockedIn, refusal: const ServerFailure(code: 'remote_not_allowed'));
      final AttendanceCubit cubit = _cubitFor(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(tester, page: AttendancePage.buildForTest(attendanceCubit: cubit), locale: locale);
      final AppLocalizations l = lookupAppLocalizations(locale);
      await tester.tap(find.text(l.attendanceOffSite));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.empHomeClockIn));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.empHomeClockIn).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(repo.sent, (at: null, remote: true));
      expect(repo.positionReads, 0);
      expect(find.textContaining(text), findsOneWidget);
      expect(find.textContaining('Instance of'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  }
}
