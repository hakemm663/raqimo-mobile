// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/attendance/domain/entities/attendance_entities.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/features/workspace/presentation/pages/employee_home_page.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:raqimo/features/approvals/presentation/cubit/waiting_cubit.dart';

import '../../support/waiting.dart';

final GlobalKey _shot = GlobalKey();

class _Attendance extends Cubit<OsState<AttendanceData>> implements AttendanceCubit {
  _Attendance(super.state);
  int clockedOut = 0;
  @override
  Future<bool> clockOut() async {
    clockedOut++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Workspace extends Cubit<OsState<WorkspaceSnapshot>> implements WorkspaceCubit {
  _Workspace(WorkspaceSnapshot s) : super(OsLoaded<WorkspaceSnapshot>(s));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(
            businessId: 'b', businessName: 'Sample Store', allBusinesses: <BusinessSummary>[]));
  @override
  String? get logoUrl => null;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Inbox extends Cubit<NotificationsState> implements NotificationsCubit {
  _Inbox() : super(const NotificationsInitial());
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

WorkspaceSnapshot _snapshot(Map<String, int> today) => (
      access: const WorkspaceAccess(
        role: WorkRole.sales,
        businessName: 'Sample Store',
        displayName: 'Sample Person',
        modules: <String>{'attendance', 'tasks', 'customers'},
        writable: <String>{'tasks'},
      ),
      today: TodayCounters(today),
    );

Future<_Attendance> _pump(WidgetTester tester, Map<String, int> today,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en'}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2
    ..padding = const FakeViewPadding(top: 100, bottom: 68)
    ..viewPadding = const FakeViewPadding(top: 100, bottom: 68);
  addTearDown(tester.view.reset);
  final DateTime start = DateTime.now().subtract(const Duration(hours: 3, minutes: 12));
  final _Attendance attendance = _Attendance(OsLoaded<AttendanceData>((
    today: AttendanceToday(
      state: ShiftState.onShift,
      workedMinutes: 170,
      clockIn: start,
      onSite: true,
      breaks: <AttendanceBreak>[
        AttendanceBreak(
            kind: BreakKind.lunch,
            start: start.add(const Duration(hours: 1)),
            end: start.add(const Duration(minutes: 82))),
      ],
      tasks: <AttendanceTask>[
        AttendanceTask(id: 't1', title: 'Call back about the quote', inProgress: true, dueDate: DateTime(2026, 12, 26)),
        const AttendanceTask(id: 't2', title: 'Prepare the sample order', inProgress: false),
      ],
    ),
    leave: const <LeaveRequest>[],
    week: null,
  )));
  final WorkspaceSnapshot snapshot = _snapshot(today);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<WaitingCubit>(create: (_) => FakeWaiting()),
          BlocProvider<WorkspaceCubit>(create: (_) => _Workspace(snapshot)),
          BlocProvider<BusinessContextCubit>(create: (_) => _Business()),
          BlocProvider<NotificationsCubit>(create: (_) => _Inbox()),
        ],
        child: EmployeeHomePage.buildForTest(snapshot: snapshot, attendanceCubit: attendance),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 400));
  return attendance;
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

  testWidgets('shows only what is waiting, and the shift can be ended', (WidgetTester tester) async {
    final _Attendance a = await _pump(tester, <String, int>{'myOverdueTasks': 2, 'followUpsDue': 3, 'openDeals': 0});
    await _save(tester, 'employee_home_dark_en');
    expect(find.text('Overdue tasks'), findsOneWidget);
    expect(find.text('Follow-ups due'), findsOneWidget);
    expect(find.text('Open deals'), findsNothing);
    await tester.tap(find.text('Clock out'));
    expect(a.clockedOut, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('says so when nothing waits, in Arabic', (WidgetTester tester) async {
    await _pump(tester, const <String, int>{}, mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'employee_home_light_ar');
    expect(find.text('لا يوجد ما ينتظرك الآن.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
