import 'dart:async';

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
import 'package:raqimo/features/customers/domain/entities/customer.dart';
import 'package:raqimo/features/customers/domain/repositories/customer_repository.dart';
import 'package:raqimo/features/customers/domain/usecases/get_customers.dart';
import 'package:raqimo/features/orders/domain/entities/checkout_params.dart';
import 'package:raqimo/features/orders/domain/entities/create_order_params.dart';
import 'package:raqimo/features/orders/domain/entities/order.dart';
import 'package:raqimo/features/orders/domain/repositories/orders_repository.dart';
import 'package:raqimo/features/orders/domain/usecases/order_usecases.dart';
import 'package:raqimo/features/orders/presentation/cubit/new_order_cubit.dart';
import 'package:raqimo/features/orders/presentation/cubit/order_detail_cubit.dart';
import 'package:raqimo/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:raqimo/features/orders/presentation/pages/new_order_page.dart';
import 'package:raqimo/features/orders/presentation/pages/order_detail_page.dart';
import 'package:raqimo/features/orders/presentation/pages/orders_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

CommerceOrder _order(OrderStatus status, {String id = 'o', String? invoice}) => CommerceOrder(
      id: id,
      orderNumber: 'ORD-$id',
      status: status,
      channel: OrderChannel.whatsapp,
      customerName: 'Sample customer',
      customerPhone: '+20 100 000 0000',
      invoiceId: invoice,
      total: 465,
      notes: 'Leave it with the doorman',
      items: const <OrderItem>[
        OrderItem(description: 'Coffee beans', quantity: 1.5, unitPrice: 210, total: 315),
        OrderItem(description: 'Paper filters', quantity: 3, unitPrice: 50, total: 150),
      ],
      createdAt: DateTime(2026, 12, 24, 10, 30),
    );

class _Repo implements OrdersRepository {
  List<CommerceOrder> orders = <CommerceOrder>[
    _order(OrderStatus.ready, id: '1'),
    _order(OrderStatus.fulfilling, id: '2'),
    _order(OrderStatus.confirmed, id: '3'),
  ];
  bool offline = false;
  final List<OrderStatus> moves = <OrderStatus>[];
  final List<CheckoutParams> bills = <CheckoutParams>[];
  final List<CreateOrderParams> created = <CreateOrderParams>[];
  final List<String> keys = <String>[];
  Failure createFails = const ServerFailure(userMessage: 'Not enough stock');

  @override
  Future<Either<Failure, OrderBatch>> getOrders(OrdersView view, {int offset = 0}) async =>
      offline ? left(const NetworkFailure()) : right((orders: orders, hasMore: false));
  @override
  Future<Either<Failure, OrderBatch>> searchOrders(String text) async =>
      right((orders: <CommerceOrder>[], hasMore: false));
  @override
  Future<Either<Failure, CommerceOrder>> getOrder(String id) async => right(orders.first);
  @override
  Future<Either<Failure, CommerceOrder>> createOrder(CreateOrderParams params, {required String clientKey}) async {
    created.add(params);
    keys.add(clientKey);
    return left(createFails);
  }

  @override
  Future<Either<Failure, CommerceOrder>> changeStatus(String orderId, OrderStatus status) async {
    if (offline) return left(const NetworkFailure());
    moves.add(status);
    return right(_order(status, id: orderId));
  }

  @override
  Future<Either<Failure, CommerceOrder>> checkout(CheckoutParams params) async {
    bills.add(params);
    return right(_order(orders.first.status, id: params.orderId, invoice: 'inv'));
  }
}

class _Workspace implements WorkspaceRepository {
  _Workspace(this.writable);
  final Set<String> writable;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: WorkRole.staff,
      businessName: 'Sample Store',
      displayName: 'Sample Person',
      modules: const <String>{'orders'},
      writable: writable));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Customers implements CustomerRepository {
  @override
  Future<Either<Failure, List<Customer>>> getCustomers({String? search}) async =>
      right(const <Customer>[Customer(id: 'c', name: 'Sample customer')]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

OrdersCubit _list(_Repo r, {Set<String> writable = const <String>{'orders', 'deliveries'}}) =>
    OrdersCubit(GetOrders(r), SearchOrders(r), GetWorkspaceAccess(_Workspace(writable)), ChangeOrderStatus(r));
OrderDetailCubit _detail(_Repo r) => OrderDetailCubit(GetOrder(r),
    GetWorkspaceAccess(_Workspace(const <String>{'orders', 'deliveries'})), ChangeOrderStatus(r), CheckoutOrder(r));

Future<void> _pump(WidgetTester tester, Widget page,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en', Size size = const Size(390, 844), double text = 1}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2;
  addTearDown(tester.view.reset);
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
      builder: (BuildContext c, Widget? w) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(text)), child: w!),
      home: page,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 400));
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

void main() {
  setUpAll(_loadFonts);

  group('OrdersCubit', () {
    test('an order that leaves the list disappears from it', () async {
      final OrdersCubit c = _list(_Repo());
      await c.load();
      await c.move((c.state as OrdersLoaded).orders.first, OrderStatus.delivered);
      expect((c.state as OrdersLoaded).orders.map((CommerceOrder o) => o.id), <String>['2', '3']);
      await c.close();
    });

    test('a failed move keeps the list and says why', () async {
      final _Repo r = _Repo();
      final OrdersCubit c = _list(r);
      await c.load();
      r.offline = true;
      expect(await c.move((c.state as OrdersLoaded).orders.first, OrderStatus.delivered), isFalse);
      final OrdersLoaded s = c.state as OrdersLoaded;
      expect(s.orders, hasLength(3));
      expect(s.error, isA<NetworkFailure>());
      expect(s.busyId, isNull);
      await c.close();
    });

    test('offline with no saved copy is a failure', () async {
      final OrdersCubit c = _list(_Repo()..offline = true);
      await c.load();
      expect((c.state as OrdersFailed).failure, isA<NetworkFailure>());
      await c.close();
    });
  });

  testWidgets('list: next step is one tap, delivered is asked first', (WidgetTester tester) async {
    final _Repo r = _Repo();
    final OrdersCubit c = _list(r);
    unawaited(c.load());
    await _pump(tester, OrdersPage.buildForTest(c));
    await _save(tester, 'orders_dark_en');
    expect(find.text('To prepare · 3'), findsOneWidget);
    await tester.tap(find.text('Mark ready'));
    await tester.pump();
    expect(r.moves, <OrderStatus>[OrderStatus.ready]);
    await tester.tap(find.text('Mark delivered').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(r.moves, hasLength(1));
    expect(find.text('Mark this order as delivered?'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await c.close();
  });

  testWidgets('someone who can only look gets no buttons', (WidgetTester tester) async {
    final OrdersCubit c = _list(_Repo(), writable: const <String>{});
    unawaited(c.load());
    await _pump(tester, OrdersPage.buildForTest(c), mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'orders_light_ar');
    expect(find.text('أصبح جاهزًا'), findsNothing);
    expect(find.byTooltip('طلب جديد'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await c.close();
  });

  testWidgets('detail: pay later makes the invoice and the button goes', (WidgetTester tester) async {
    final _Repo r = _Repo();
    final OrderDetailCubit c = _detail(r);
    unawaited(c.load('1'));
    await _pump(tester, OrderDetailPage.buildForTest(c));
    await _save(tester, 'order_detail_dark_en');
    await tester.tap(find.text('Invoice'));
    await tester.pumpAndSettle();
    await _save(tester, 'order_checkout_dark_en');
    await tester.tap(find.text('Pay later'));
    await tester.pumpAndSettle();
    expect(r.bills.single.paymentMethod, isNull);
    expect(find.text('Invoice'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await c.close();
  });

  testWidgets('new order: a refusal from the server keeps the form', (WidgetTester tester) async {
    final _Repo r = _Repo();
    final NewOrderCubit c = NewOrderCubit(GetCustomers(_Customers()), CreateOrder(r));
    unawaited(c.load());
    await _pump(
        tester,
        NewOrderPage.buildForTest(c, lines: const <NewOrderLine>[
          NewOrderLine(productId: 'p', name: 'Coffee beans', unitPrice: 210, quantity: 2, max: 9),
          NewOrderLine(productId: 'q', name: 'Paper filters', unitPrice: 50),
        ]),
        mode: ThemeMode.light,
        lang: 'ar');
    await _save(tester, 'new_order_light_ar');
    await tester.tap(find.textContaining('إنشاء الطلب'));
    await tester.pump();
    expect(r.created.single.total, 470);
    expect(find.textContaining('Coffee beans'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await c.close();
  });

  testWidgets('no overflow on a 320 px phone with large text', (WidgetTester tester) async {
    final _Repo r = _Repo();
    final OrdersCubit list = _list(r);
    unawaited(list.load());
    await _pump(tester, OrdersPage.buildForTest(list), size: const Size(320, 640), text: 1.5);
    final OrderDetailCubit detail = _detail(r);
    unawaited(detail.load('1'));
    await _pump(tester, OrderDetailPage.buildForTest(detail), size: const Size(320, 640), text: 1.5);
    await tester.pumpWidget(const SizedBox());
    await list.close();
    await detail.close();
  });

  test('an order that got no answer is asked for with the same key, a refused one with a new key', () async {
    final _Repo repo = _Repo()..createFails = const NetworkFailure();
    final NewOrderCubit c = NewOrderCubit(_NoCustomers(), CreateOrder(repo));
    addTearDown(c.close);
    CreateOrderParams order(int quantity) => CreateOrderParams(
          lines: <NewOrderLine>[NewOrderLine(productId: 'p', name: 'Tea', unitPrice: 5, quantity: quantity)],
          currency: 'EGP',
        );
    await c.save(order(1));
    await c.save(order(1));
    expect(repo.keys.toSet(), hasLength(1));
    repo.createFails = const ServerFailure(userMessage: 'Not enough stock');
    await c.save(order(1));
    await c.save(order(1));
    expect(repo.keys.toSet(), hasLength(2));
    await c.save(order(2));
    expect(repo.keys.toSet(), hasLength(3));
  });
}

class _NoCustomers extends Fake implements GetCustomers {}
