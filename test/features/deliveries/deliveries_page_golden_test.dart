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
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/deliveries/presentation/pages/deliveries_page.dart';
import 'package:raqimo/features/deliveries/domain/entities/delivery_detail.dart' show DeliveryDetail;
import 'package:raqimo/features/deliveries/domain/entities/new_delivery.dart';
import 'package:raqimo/features/deliveries/domain/repositories/delivery_detail_repository.dart';
import 'package:raqimo/features/deliveries/domain/usecases/delivery_detail_usecases.dart';
import 'package:raqimo/features/deliveries/presentation/cubit/new_delivery_cubit.dart';
import 'package:raqimo/features/deliveries/presentation/pages/new_delivery_page.dart';
import 'package:raqimo/features/orders/domain/entities/order.dart';
import 'package:raqimo/features/orders/domain/repositories/orders_repository.dart';
import 'package:raqimo/features/orders/domain/usecases/order_usecases.dart';
import 'package:raqimo/features/team/domain/entities/team_location.dart';
import 'package:raqimo/features/team/domain/repositories/team_location_repository.dart';
import 'package:raqimo/features/team/domain/usecases/team_location_usecases.dart';
import 'package:raqimo/features/team/presentation/widgets/team_map.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

// Active deliveries: 1 without courier, 1 with courier
final List<Delivery> _ownerData = <Delivery>[
  const Delivery(
    id: '1', status: 'assigned',
    recipientName: 'Ahmed Mansour', recipientPhone: '+201001234567',
    address: '12 Tahrir Square', city: 'Cairo', orderNumber: 'ORD-001',
    destLat: 30.0444, destLng: 31.2357,
    // No courierId → "Needs a courier"
  ),
  const Delivery(
    id: '2', status: 'in_transit',
    recipientName: 'Sara Hassan', recipientPhone: '+201009876543',
    address: '44 Zamalek St', city: 'Cairo', orderNumber: 'ORD-002',
    destLat: 30.0616, destLng: 31.2234,
    courierId: 'cid-7f3a8b2e-09d1', // assigned courier
  ),
  // delivered item — local filter must exclude it from active view
  const Delivery(
    id: '3',
    status: 'delivered',
    recipientName: 'Mohamed Ali',
    address: '7 El Korba',
    city: 'Heliopolis',
    orderNumber: 'ORD-003',
    courierId: 'cid-abc123',
  ),
];

// Courier has 3 items: 1 active next stop + 1 assigned later + 1 delivered
final List<Delivery> _courierData = <Delivery>[
  const Delivery(
    id: '10',
    status: 'in_transit',
    recipientName: 'Khalid Ibrahim',
    recipientPhone: '+201112223344',
    address: '55 Nasr Road',
    city: 'Nasr City',
    orderNumber: 'ORD-010',
    destLat: 30.0708,
    destLng: 31.3268,
  ),
  const Delivery(
    id: '11',
    status: 'assigned',
    recipientName: 'Nada Samir',
    address: '21 Abbas El Akkad',
    city: 'Cairo',
    orderNumber: 'ORD-011',
  ),
  const Delivery(
    id: '12',
    status: 'delivered',
    recipientName: 'Youssef Fawzi',
    address: '3 Makram Ebeid',
    city: 'Cairo',
    orderNumber: 'ORD-012',
  ),
];

class _FakeRepo implements WorkspaceRepository, LocationRepository {
  _FakeRepo(this._data);
  final List<Delivery> _data;

  @override
  Future<Either<Failure, List<Delivery>>> deliveries({
    required bool mine,
    required bool active,
  }) async =>
      right(_data);

  @override
  Future<Either<Failure, Delivery>> deliveryProgress(String id, String status,
          {String? note, GeoPoint? at, double? cash}) async =>
      right(const Delivery(id: '1', status: 'picked_up'));

  @override
  Future<Either<Failure, Unit>> pingLocation(String id, GeoPoint at) async => right(unit);

  @override
  Future<Either<Failure, List<TeamMember>>> team() async => right(const <TeamMember>[]);

  @override
  Future<Either<Failure, Delivery>> assignCourier(String id, String? courierUserId) async =>
      right(const Delivery(id: '1', status: 'assigned'));

  @override
  Future<GeoPoint?> current() async => null;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Never asked for anything: the page only reads the unread count.
class _FakeInbox implements NotificationsRepository, WorkspaceRepository {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _NewDeliveryRepo
    implements OrdersRepository, WorkspaceRepository, TeamLocationRepository, DeliveryDetailRepository {
  NewDelivery? created;
  @override
  Future<Either<Failure, OrderBatch>> getOrders(OrdersView view, {int offset = 0}) async => right((
        orders: <CommerceOrder>[
          CommerceOrder(
              id: 'o',
              orderNumber: 'ORD-021',
              status: OrderStatus.ready,
              customerName: 'Sample customer',
              total: 850,
              createdAt: DateTime(2026, 12, 25)),
        ],
        hasMore: false,
      ));
  @override
  Future<Either<Failure, List<TeamMember>>> team() async =>
      right(const <TeamMember>[TeamMember(userId: 'u', role: WorkRole.courier, name: 'Sample courier')]);
  @override
  Future<Either<Failure, DeliveryDetail>> create(NewDelivery delivery) async {
    created = delivery;
    return right(const DeliveryDetail(id: 'd', status: 'pending'));
  }

  @override
  dynamic noSuchMethod(Invocation i) => i.memberName == #geofence || i.memberName == #companyGeofence
      ? Future<Either<Failure, CompanyGeofence?>>.value(right(null))
      : throw UnimplementedError('${i.memberName}');
}

DeliveriesCubit _ownerCubit() {
  final _FakeRepo r = _FakeRepo(_ownerData);
  return DeliveriesCubit(GetDeliveries(r), UpdateDeliveryProgress(r), PingDeliveryLocation(r), GetCurrentPosition(r),
      AssignCourier(r), GetTeam(r));
}

DeliveriesCubit _courierCubit() {
  final _FakeRepo r = _FakeRepo(_courierData);
  final DeliveriesCubit c = DeliveriesCubit(GetDeliveries(r), UpdateDeliveryProgress(r), PingDeliveryLocation(r),
      GetCurrentPosition(r), AssignCourier(r), GetTeam(r))
    ..mine = true;
  return c;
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

  // The native map and location plugins do not exist in tests.
  setUp(() {
    final TestDefaultBinaryMessenger m = TestWidgetsFlutterBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(SystemChannels.platform_views, (MethodCall _) async => 1);
    m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/geolocator'), (MethodCall _) async => false);
  });

  testWidgets('deliveries owner — dark EN', (WidgetTester tester) async {
    final DeliveriesCubit cubit = _ownerCubit();
    await cubit.load();
    await _pump(tester,
        page: DeliveriesPage.buildForTest(cubit: cubit), mode: ThemeMode.dark, locale: const Locale('en'));
    await _save(tester, 'deliveries_owner_dark_en');
    expect(find.byType(Scaffold), findsOneWidget);
    // The board refreshes itself while couriers are out: stop its timer.
    await cubit.close();
  });

  testWidgets('deliveries courier — light AR', (WidgetTester tester) async {
    final DeliveriesCubit cubit = _courierCubit();
    await cubit.load();
    await _pump(tester,
        page: DeliveriesPage.buildForTest(mine: true, cubit: cubit), mode: ThemeMode.light, locale: const Locale('ar'));
    await _save(tester, 'deliveries_courier_light_ar');
    expect(find.byType(Scaffold), findsOneWidget);
    // Close cubit before framework checks for pending timers.
    await cubit.close();
  });

  testWidgets('new delivery — an address switches the button on', (WidgetTester tester) async {
    TeamMap.debugDisableMap = true;
    addTearDown(() => TeamMap.debugDisableMap = false);
    final _NewDeliveryRepo r = _NewDeliveryRepo();
    final NewDeliveryCubit cubit = NewDeliveryCubit(GetOrders(r), GetTeam(r), GetCompanyGeofence(r), CreateDelivery(r));
    addTearDown(cubit.close);
    await cubit.load();
    await _pump(tester, page: NewDeliveryPage.buildForTest(cubit));
    await _save(tester, 'delivery_new_dark_en');

    final Finder address = find.widgetWithText(RqField, 'Address');
    await tester.scrollUntilVisible(address, 200, scrollable: find.byType(Scrollable).first);
    await tester.enterText(address, '5 Nile St');
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Create delivery'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Create delivery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create delivery'));
    await tester.pump();
    expect(r.created?.address, '5 Nile St');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
