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
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/team/domain/entities/team_location.dart';
import 'package:raqimo/features/team/domain/repositories/team_location_repository.dart';
import 'package:raqimo/features/team/domain/usecases/team_location_usecases.dart';
import 'package:raqimo/features/team/presentation/cubit/team_board_cubit.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/team/domain/repositories/address_repository.dart';
import 'package:raqimo/features/team/domain/usecases/address_usecases.dart';
import 'package:raqimo/features/team/presentation/cubit/workplace_cubit.dart';
import 'package:raqimo/features/team/presentation/pages/workplace_page.dart';
import 'package:raqimo/features/team/presentation/widgets/workplace_map_card.dart';
import 'package:raqimo/features/team/presentation/pages/team_page.dart';
import 'package:raqimo/features/team/presentation/widgets/team_map.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

DateTime _ago(int m) => DateTime.now().subtract(Duration(minutes: m));

const TeamOverview _overview = TeamOverview(
  activeEmployees: 6,
  pendingLeave: 1,
  directory: <TeamDirectoryEntry>[
    TeamDirectoryEntry(id: 'e1', fullName: 'Mona Khaled', jobTitle: 'Store manager', state: TeamState.present),
    TeamDirectoryEntry(id: 'e2', fullName: 'Omar Fathi', jobTitle: 'Cashier', state: TeamState.late),
    TeamDirectoryEntry(id: 'e3', fullName: 'Sara Hassan', jobTitle: 'Sales', state: TeamState.onLeave),
    TeamDirectoryEntry(id: 'e4', fullName: 'Youssef Adel', jobTitle: 'Courier', state: TeamState.checkedOut),
    TeamDirectoryEntry(id: 'e5', fullName: 'Nour Samy', jobTitle: 'Accountant', state: TeamState.notIn),
  ],
);

final List<LeaveRequest> _leave = <LeaveRequest>[
  LeaveRequest(
    id: 'lr1',
    userId: 'u1',
    kind: 'annual',
    start: DateTime(2027, 1, 10),
    end: DateTime(2027, 1, 12),
    status: 'pending',
    reason: 'Family trip',
    employeeName: 'Mona Khaled',
  ),
];

final List<TeamMemberLocation> _locations = <TeamMemberLocation>[
  TeamMemberLocation(
      userId: 'u1', name: 'Mona Khaled', lat: 30.044, lng: 31.235, withinGeofence: true, clockInAt: _ago(180)),
  TeamMemberLocation(
      userId: 'u2', name: 'Omar Fathi', lat: 30.047, lng: 31.239, withinGeofence: false, clockInAt: _ago(40)),
  TeamMemberLocation(
      userId: 'u4',
      name: 'Youssef Adel',
      lat: 30.041,
      lng: 31.230,
      withinGeofence: true,
      clockInAt: _ago(500),
      clockOutAt: _ago(20)),
];

const CompanyGeofence _geofence = CompanyGeofence(lat: 30.0444, lng: 31.2357, radiusM: 200);

class _FakeRepo implements TeamLocationRepository, WorkspaceRepository, LocationRepository {
  _FakeRepo({this.geofenceData = _geofence});
  final CompanyGeofence? geofenceData;
  bool offline = false;
  GeoPoint? here;
  final List<({String id, bool approve})> decided = <({String id, bool approve})>[];

  @override
  Future<Either<Failure, TeamOverview>> overview() async => right(_overview);
  @override
  Future<Either<Failure, List<TeamMemberLocation>>> teamLocations() async => right(_locations);
  @override
  Future<Either<Failure, CompanyGeofence?>> geofence() async =>
      offline ? left(const NetworkFailure()) : right(geofenceData);
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(const WorkspaceAccess(
      role: WorkRole.owner, businessName: 'Raqimo', displayName: 'Test', modules: <String>{}, writable: <String>{}));
  @override
  Future<Either<Failure, CompanyGeofence?>> setGeofence(
          {required double lat, required double lng, required int radiusM}) async =>
      right(CompanyGeofence(lat: lat, lng: lng, radiusM: radiusM));
  @override
  Future<Either<Failure, List<LeaveRequest>>> leave() async => right(_leave);
  @override
  Future<Either<Failure, Unit>> decideLeave(String id, bool approve) async {
    decided.add((id: id, approve: approve));
    return right(unit);
  }

  @override
  Future<Either<Failure, String>> createEmployee(
          {required String name, required String email, required WorkRole role, String? jobTitle}) async =>
      right('emp');
  @override
  Future<GeoPoint?> current() async => here;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _NoAddresses implements AddressRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

WorkplaceCubit _workplace(_FakeRepo r) => WorkplaceCubit(GetWorkspaceAccess(r), GetCompanyGeofence(r),
    GetTeamLocations(r), GetCurrentPosition(r), SetCompanyGeofence(r), SearchAddress(_NoAddresses()));

class _FakeInbox implements NotificationsRepository, WorkspaceRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

TeamBoardCubit _cubit(_FakeRepo f) => TeamBoardCubit(
      GetTeamOverview(f),
      GetLeave(f),
      GetTeamLocations(f),
      GetCompanyGeofence(f),
      DecideLeave(f),
      CreateEmployee(f),
      SetCompanyGeofence(f),
      GetCurrentPosition(f),
    );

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
  await tester.pumpAndSettle();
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

  setUp(() {
    // The native map cannot run in a widget test; draw the placeholder instead.
    TeamMap.debugDisableMap = true;
    final TestDefaultBinaryMessenger m = TestWidgetsFlutterBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/geolocator'), (MethodCall _) async => false);
  });
  tearDown(() => TeamMap.debugDisableMap = false);

  for (final (String name, ThemeMode mode, Locale locale) in <(String, ThemeMode, Locale)>[
    ('team_dark_en', ThemeMode.dark, Locale('en')), // ignore: prefer_const_constructors
    ('team_light_ar', ThemeMode.light, Locale('ar')), // ignore: prefer_const_constructors
  ]) {
    testWidgets(name, (WidgetTester tester) async {
      final TeamBoardCubit cubit = _cubit(_FakeRepo());
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(tester, page: TeamPage.buildForTest(cubit: cubit), mode: mode, locale: locale);
      expect(tester.takeException(), isNull);
      await _save(tester, name);
      await tester.drag(find.byType(ListView), const Offset(0, -620));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _save(tester, '${name}_low');
    });
  }

  testWidgets('Approve sends the decision to the server', (WidgetTester tester) async {
    final _FakeRepo repo = _FakeRepo();
    final TeamBoardCubit cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TeamPage.buildForTest(cubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    await tester.scrollUntilVisible(find.text(l.attendanceApprove), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text(l.attendanceApprove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.attendanceApprove));
    await tester.pumpAndSettle();
    expect(repo.decided, <({String id, bool approve})>[(id: 'lr1', approve: true)]);
  });

  testWidgets('narrow 320 px with 1.5 text scale does not overflow', (WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(320, 1400) * 2
      ..padding = const FakeViewPadding(top: 80, bottom: 48)
      ..viewPadding = const FakeViewPadding(top: 80, bottom: 48);
    addTearDown(tester.view.reset);
    final TeamBoardCubit cubit = _cubit(_FakeRepo());
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (BuildContext ctx, Widget? child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.5)),
        child: child!,
      ),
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
        child: TeamPage.buildForTest(cubit: cubit),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('workplace card says how far away I am', (WidgetTester tester) async {
    final _FakeRepo repo = _FakeRepo()..here = const GeoPoint(37.422, -122.084);
    final WorkplaceCubit cubit = _workplace(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester,
        page: Scaffold(
            body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 70, 16, 0),
                children: <Widget>[WorkplaceMapCard.buildForTest(cubit: cubit)])));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(l.teamWhereAmI));
    await tester.pumpAndSettle();
    expect(find.textContaining('km'), findsOneWidget);
    expect(find.text(l.teamChangeWorkplace), findsOneWidget);
    await _save(tester, 'workplace_card_dark_en');
  });

  testWidgets('workplace editor never offers to save a place it could not load', (WidgetTester tester) async {
    final _FakeRepo repo = _FakeRepo()..offline = true;
    final WorkplaceCubit cubit = _workplace(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester,
        page: WorkplacePage.buildForTest(cubit: cubit), mode: ThemeMode.light, locale: const Locale('ar'));
    final AppLocalizations l = lookupAppLocalizations(const Locale('ar'));
    expect(find.text(l.save), findsNothing);
    repo.offline = false;
    await tester.tap(find.text(l.retry));
    await tester.pumpAndSettle();
    expect(find.text(l.save), findsOneWidget);
    await _save(tester, 'workplace_edit_light_ar');
  });

  testWidgets('with no workplace yet, Save waits for a pin', (WidgetTester tester) async {
    final WorkplaceCubit cubit = _workplace(_FakeRepo(geofenceData: null));
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: WorkplacePage.buildForTest(cubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.teamWorkplacePickFirst), findsOneWidget);
    expect(tester.widget<RqButton>(find.widgetWithText(RqButton, l.save)).onPressed, isNull);
  });

  testWidgets('no workplace set shows the set-workplace card', (WidgetTester tester) async {
    final TeamBoardCubit cubit = _cubit(_FakeRepo(geofenceData: null));
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: TeamPage.buildForTest(cubit: cubit));
    final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.teamSetWorkplaceTitle), findsOneWidget);
  });
}
