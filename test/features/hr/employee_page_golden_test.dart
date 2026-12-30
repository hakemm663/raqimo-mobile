// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/hr/domain/entities/employee.dart';
import 'package:raqimo/features/hr/domain/entities/hr_file.dart';
import 'package:raqimo/features/hr/domain/entities/new_review.dart';
import 'package:raqimo/features/hr/domain/entities/payslip.dart';
import 'package:raqimo/features/hr/domain/repositories/employee_repository.dart';
import 'package:raqimo/features/hr/domain/repositories/payslip_repository.dart';
import 'package:raqimo/features/hr/domain/repositories/shift_repository.dart';
import 'package:raqimo/features/hr/domain/usecases/employee_usecases.dart';
import 'package:raqimo/features/hr/domain/usecases/payslip_usecases.dart';
import 'package:raqimo/features/hr/domain/usecases/shift_usecases.dart';
import 'package:raqimo/features/hr/presentation/cubit/employee_cubit.dart';
import 'package:raqimo/features/hr/presentation/pages/employee_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();
DateTime _d(int back) => DateTime.now().subtract(Duration(days: back));

final Employee _mona = Employee(
  id: 'emp1',
  userId: 'u1',
  employeeCode: 'E-007',
  fullName: 'Mona Khaled',
  email: 'mona@shop.com',
  phone: '01001234567',
  jobTitle: 'Cashier',
  department: 'Front desk',
  employmentType: 'full_time',
  workMode: 'onsite',
  startDate: DateTime(2025, 3, 1),
  status: 'active',
  accessRole: 'cashier',
  shiftName: 'Morning',
  shiftStart: '09:00',
  shiftEnd: '17:00',
  annualLeaveDays: 21,
  sickLeaveDays: 7,
  hasLogin: true,
);

List<EmployeeDay> _days() {
  final DateTime n = DateTime.now();
  DateTime at(int back, int h, int m) => DateTime(n.year, n.month, n.day - back, h, m);
  return <EmployeeDay>[
    EmployeeDay(
        date: DateTime(n.year, n.month, n.day),
        clockIn: at(0, 9, 2),
        workedMinutes: 300,
        breakMinutes: 20,
        onBreakNow: true),
    EmployeeDay(
        date: DateTime(_d(1).year, _d(1).month, _d(1).day),
        clockIn: at(1, 9, 0),
        clockOut: at(1, 17, 10),
        workedMinutes: 470,
        breakMinutes: 30),
    EmployeeDay(
        date: DateTime(_d(2).year, _d(2).month, _d(2).day),
        clockIn: at(2, 8, 55),
        workedMinutes: 0,
        breakMinutes: 0,
        missingClockOut: true),
    EmployeeDay(
        date: DateTime(_d(3).year, _d(3).month, _d(3).day),
        clockIn: at(3, 9, 5),
        clockOut: at(3, 16, 40),
        workedMinutes: 420,
        breakMinutes: 35),
  ];
}

class _Repo implements EmployeeRepository {
  @override
  Future<Either<Failure, Employee>> employee(String id) async => right(_mona);
  @override
  Future<Either<Failure, Employee>> archive(String id) async => right(_mona);
  @override
  Future<Either<Failure, Employee>> restore(String id) async => right(_mona);
  @override
  Future<Either<Failure, Employee>> update(String id, EmployeeFields f) async => right(_mona);
  @override
  Future<Either<Failure, List<EmployeeDay>>> attendance(String u, DateTime f, DateTime t) async => right(_days());
  @override
  Future<Either<Failure, List<HrDocument>>> documents(String id) async => right(<HrDocument>[
        HrDocument(id: 'd1', title: 'Employment contract', category: 'contract', createdAt: DateTime(2025, 3, 1))
      ]);
  @override
  Future<Either<Failure, List<HrGoal>>> goals(String id) async =>
      right(const <HrGoal>[HrGoal(id: 'g1', title: 'Raise basket size', progress: 60, status: 'active')]);
  @override
  Future<Either<Failure, Unit>> addDocument(String id, NewHrDocument document) async => right(unit);

  @override
  Future<Either<Failure, List<HrReview>>> reviews(String employeeId) async => right(<HrReview>[
        HrReview(
            id: 'r1', period: 'Q4 2026', rating: 4, strengths: 'Kind to customers', createdAt: DateTime(2026, 12, 20))
      ]);

  @override
  Future<Either<Failure, Unit>> addReview(String employeeId, NewReview review) async => right(unit);

  @override
  Future<Either<Failure, List<WorkTask>>> tasks(String u) async =>
      right(const <WorkTask>[WorkTask(id: 't1', title: 'Pack the morning orders', status: 'todo', priority: 'high')]);
}

class _Ws implements WorkspaceRepository {
  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() async => <LeaveRequest>[
        LeaveRequest(
            id: 'lr1',
            userId: 'u1',
            kind: 'annual',
            start: DateTime(2027, 1, 10),
            end: DateTime(2027, 1, 14),
            status: 'pending',
            reason: 'Family trip'),
      ].let(right);
  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool a) async => right(unit);
  @override
  Future<Either<Failure, String>> documentUrl(String id) async => right('https://files/$id');
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

class _Pay implements PayslipRepository {
  @override
  Future<Either<Failure, List<Payslip>>> myPayslips(String id) async => right(<Payslip>[
        Payslip(
            id: 'p1',
            employeeId: id,
            periodMonth: '2026-11',
            gross: 6000,
            deductions: 600,
            net: 5400,
            createdAt: DateTime(2026, 12, 1),
            paidAt: DateTime(2026, 12, 2)),
      ]);
}

EmployeeCubit _cubit() {
  final _Repo r = _Repo();
  final _Ws w = _Ws();
  final _Pay p = _Pay();
  return EmployeeCubit('emp1',
      getEmployee: GetEmployee(r),
      getAttendance: GetEmployeeAttendance(r),
      getDocuments: GetEmployeeDocuments(r),
      getGoals: GetEmployeeGoals(r),
      getTasks: GetEmployeeTasks(r),
      getPayslips: GetMyPayslips(p),
      getLeave: GetLeave(w),
      updateEmployee: UpdateEmployee(r),
      archiveEmployee: ArchiveEmployee(r),
      restoreEmployee: RestoreEmployee(r),
      decideLeave: DecideLeave(w),
      documentUrl: GetHrDocumentUrl(w),
      addDocument: AddEmployeeDocument(r),
      getReviews: GetEmployeeReviews(r),
      addReview: AddEmployeeReview(r),
      getShifts: GetShifts(_Shifts()));
}

Future<void> _pump(WidgetTester tester, EmployeeCubit cubit,
    {ThemeMode mode = ThemeMode.dark,
    Locale locale = const Locale('en'),
    Size size = const Size(390, 844),
    double scale = 1}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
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
      builder: (BuildContext ctx, Widget? child) =>
          MediaQuery.withClampedTextScaling(minScaleFactor: scale, maxScaleFactor: scale, child: child!),
      home: EmployeePage.buildForTest(cubit: cubit),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 400));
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

class _Shifts extends Fake implements ShiftRepository {}

void main() {
  setUpAll(_loadFonts);

  for (final (String name, ThemeMode mode, Locale locale) in <(String, ThemeMode, Locale)>[
    ('employee_dark_en', ThemeMode.dark, const Locale('en')),
    ('employee_light_ar', ThemeMode.light, const Locale('ar')),
  ]) {
    testWidgets(name, (WidgetTester tester) async {
      final EmployeeCubit cubit = _cubit();
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(tester, cubit, mode: mode, locale: locale);
      expect(tester.takeException(), isNull);
      await _save(tester, name);
      await tester.drag(find.byType(ListView).first, const Offset(0, -520));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      await _save(tester, '${name}_low');
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('narrow 320px with large text does not overflow', (WidgetTester tester) async {
    final EmployeeCubit cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, cubit, size: const Size(320, 740), scale: 1.5);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a goal at 60 reads 60%, not 0.6%', (WidgetTester tester) async {
    final EmployeeCubit cubit = _cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, cubit, size: const Size(390, 1600));
    await tester.ensureVisible(find.text('Goals'));
    await tester.tap(find.text('Goals'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('60%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
