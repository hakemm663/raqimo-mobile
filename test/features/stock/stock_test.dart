import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/notifications/domain/entities/app_notification.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/pos/domain/entities/cashier_review.dart';
import 'package:raqimo/features/pos/domain/entities/pos_shift.dart';
import 'package:raqimo/features/pos/domain/repositories/pos_repository.dart';
import 'package:raqimo/features/pos/domain/usecases/pos_usecases.dart';
import 'package:raqimo/features/pos/presentation/cubit/cashier_review_cubit.dart';
import 'package:raqimo/features/pos/presentation/pages/cashier_review_page.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/products/presentation/pages/product_detail_page.dart';
import 'package:raqimo/features/stock/data/models/stock_models.dart';
import 'package:raqimo/features/stock/domain/entities/stock.dart';
import 'package:raqimo/features/stock/domain/repositories/stock_repository.dart';
import 'package:raqimo/features/stock/domain/usecases/stock_usecases.dart';
import 'package:raqimo/features/stock/presentation/cubit/stock_cubit.dart';
import 'package:raqimo/features/stock/presentation/cubit/stock_movements_cubit.dart';
import 'package:raqimo/features/stock/presentation/pages/stock_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();
final DateTime _now = DateTime.now();

Product _p(String id, String name, double? stock, {bool batches = false, String? parent, String? label}) => Product(
      id: id,
      name: name,
      unit: 'piece',
      unitPrice: 40,
      isActive: true,
      timesSold: 0,
      totalQty: 0,
      totalRevenue: 0,
      trackStock: stock != null,
      stockQty: stock,
      trackBatches: batches,
      parentId: parent,
      variantLabel: label,
    );

final List<Product> _shop = <Product>[
  _p('shirt', 'Shirt', 40), // a style: its sizes hold the stock
  _p('m', 'Shirt', 30, parent: 'shirt', label: 'M'),
  _p('l', 'Shirt', 2, parent: 'shirt', label: 'L'),
  _p('tea', 'Mint tea', 0),
  _p('milk', 'Fresh milk', 12, batches: true),
  _p('visit', 'Delivery', null),
];

class _Products implements ProductRepository {
  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts(
          {String? search, bool activeOnly = true, int? limit, int? offset}) async =>
      right((products: _shop.skip(offset ?? 0).toList(), total: _shop.length));
  @override
  Future<Either<Failure, Product>> getProduct(String id) async => right(_p(id, 'Mint tea', 24));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Sample', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Workspace implements WorkspaceRepository {
  bool write = true;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: WorkRole.owner,
      businessName: 'Sample',
      modules: const <String>{'inventory'},
      writable: <String>{if (write) 'inventory'}));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Stock implements StockRepository {
  final List<StockChange> recorded = <StockChange>[];
  final List<ReceiveBatchItem> received = <ReceiveBatchItem>[];
  final List<String> gone = <String>[];
  Failure? fails;

  @override
  Future<Either<Failure, List<StockMovement>>> getMovements({String? productId, int offset = 0}) async =>
      right(<StockMovement>[
        StockMovement(
            id: '1',
            productId: 'm',
            productName: 'Shirt · M',
            change: -2,
            reason: StockReason.orderReserve,
            at: _now,
            orderId: 'o',
            byId: 'u'),
        StockMovement(
            id: '2',
            productId: 'tea',
            productName: 'Mint tea',
            change: 24,
            reason: StockReason.purchase,
            at: _now,
            note: 'Monday delivery',
            byId: 'u'),
        StockMovement(
            id: '3',
            productId: 'l',
            productName: 'Shirt · L',
            change: -1,
            reason: StockReason.adjustment,
            at: _now.subtract(const Duration(days: 2))),
      ]);
  @override
  Future<Either<Failure, Unit>> record(StockChange c) async {
    if (fails case final Failure f) return left(f);
    recorded.add(c);
    return right(unit);
  }

  @override
  Future<Either<Failure, List<StockBatch>>> getBatches({required int withinDays}) async => right(<StockBatch>[
        if (gone.isEmpty)
          StockBatch(
              id: 'b1',
              productId: 'milk',
              productName: 'Fresh milk',
              left: 3,
              expires: _now.subtract(const Duration(days: 1)),
              number: 'A-1'),
        StockBatch(
            id: 'b2',
            productId: 'milk',
            productName: 'Fresh milk',
            left: 9,
            expires: _now.add(const Duration(days: 12)),
            number: 'A-2'),
      ]);
  @override
  Future<Either<Failure, Unit>> receiveBatches(List<ReceiveBatchItem> items) async {
    received.addAll(items);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> writeOffBatch(String id) async {
    gone.add(id);
    return right(unit);
  }

  @override
  Future<Either<Failure, Map<String, String>>> getPeople() async => right(<String, String>{'u': 'Mona'});
}

class _News implements NotificationsRepository {
  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() async => right(<AppNotification>[
        AppNotification(
            id: 'n',
            type: 'shift_difference',
            titleEn: 'Drawer short by EGP 19.20',
            titleAr: 'عجز في الدرج 19.20 ج.م',
            bodyEn: 'Mona closed the shift',
            bodyAr: 'منى أغلقت الوردية',
            createdAt: _now),
        AppNotification(
            id: 'x',
            type: 'invoice_viewed',
            titleEn: 'Invoice opened',
            titleAr: 'فُتحت الفاتورة',
            bodyEn: '',
            bodyAr: '',
            createdAt: _now),
      ]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Pos implements PosRepository {
  @override
  Future<Either<Failure, CashierReview>> getReview(DateTime from) async => right(CashierReview(
        byMethod: const <({double amount, String method})>[
          (method: 'cash', amount: 1820.5),
          (method: 'card', amount: 640),
          (method: 'instapay', amount: 210)
        ],
        cashiers: const <CashierTotal>[
          CashierTotal(id: 'u', name: 'Mona', sales: 9, taken: 1930.5, cash: 1290.5),
          CashierTotal(id: 'k', name: null, sales: 3, taken: 740, cash: 530),
        ],
        shifts: <PosShift>[
          PosShift(id: 's1', openingCash: 500, openedAt: _now, cashier: 'Mona', salesCount: 9, expectedCash: 1790.5),
          PosShift(
              id: 's2',
              openingCash: 500,
              openedAt: _now,
              closedAt: _now,
              cashier: 'Karim',
              salesCount: 3,
              expectedCash: 1030,
              countedCash: 1010,
              difference: -20),
        ],
        returns: <CounterReturn>[
          CounterReturn(orderId: 'o1', number: 'RET-1', at: _now, total: 57, by: 'Mona', reason: 'Wrong size'),
        ],
        sales: <CounterSale>[
          CounterSale(
              orderId: 'o1',
              number: 'ORD-9',
              at: _now,
              sellerId: 'u',
              cancelled: false,
              paid: 287.28,
              value: 252,
              items: const [(quantity: 2, name: 'Mint tea'), (quantity: 1, name: 'Fresh orange')]),
          CounterSale(
              orderId: 'o2',
              number: 'ORD-8',
              at: _now,
              sellerId: 'u',
              cancelled: false,
              value: 90,
              customer: 'Sample customer',
              items: const [(quantity: 1, name: 'Shirt · M')]),
          CounterSale(
              orderId: 'o3',
              number: 'ORD-7',
              at: _now,
              sellerId: 'k',
              cancelled: true,
              value: 40,
              items: const [(quantity: 1, name: 'Mint tea')]),
        ],
      ));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

Future<void> _pump(WidgetTester tester, Widget page,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2;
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
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final ui.Image image =
        await (_shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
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
  if (Platform.environment['ICON_FONT'] case final String icons) await load('MaterialIcons', <String>[icons]);
}

void main() {
  final GetIt g = GetIt.instance;
  late _Stock stock;
  final _Workspace workspace = _Workspace();
  setUpAll(_loadFonts);
  setUp(() async {
    await g.reset();
    stock = _Stock();
    workspace.write = true;
    g
      ..registerSingleton(GetCatalog(_Products()))
      ..registerSingleton(GetProduct(_Products()))
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(RecordStock(stock))
      ..registerSingleton(ReceiveBatches(stock))
      ..registerSingleton(WriteOffBatch(stock))
      ..registerFactory(() => StockMovementsCubit(GetStockMovements(stock), GetWorkspaceAccess(workspace)));
  });
  tearDownAll(g.reset);

  StockCubit cubit() => StockCubit(GetCatalog(_Products()), GetStockMovements(stock), GetExpiringBatches(stock),
      GetStockPeople(stock), GetWorkspaceAccess(workspace));
  Finder t(String s) => find.textContaining(s);
  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> openPage(WidgetTester tester, {ThemeMode mode = ThemeMode.dark, String lang = 'en'}) async {
    final StockCubit c = cubit();
    unawaited(c.load());
    addTearDown(c.close);
    await _pump(tester, StockPage.buildForTest(c), mode: mode, lang: lang);
  }

  test('reads the fields the server sends', () {
    final StockMovement m = stockMovementFromJson(<String, dynamic>{
      'id': '1',
      'product_id': 'p',
      'qty_change': '-2.5',
      'reason': 'order_reserve',
      'order_id': 'o',
      'note': null,
      'created_by': 'u',
      'created_at': '2026-12-25T10:00:00Z',
      'product': <String, dynamic>{'id': 'p', 'name': 'Mint tea', 'sku': null},
    });
    expect((m.change, m.reason, m.productName, m.orderId), (-2.5, StockReason.orderReserve, 'Mint tea', 'o'));
    final StockBatch b = stockBatchFromJson(<String, dynamic>{
      'id': 'b',
      'product_id': 'p',
      'batch_no': 'A',
      'expiry_date': '2026-12-25',
      'qty_left': 3,
      'product': <String, dynamic>{'name': 'Shirt', 'variant_label': 'M'},
    });
    expect((b.left, b.productName), (3, 'Shirt · M'));
    expect(b.daysLeft(DateTime(2026, 12, 25, 23, 59)), 0);
    expect(b.daysLeft(DateTime(2026, 12, 26)), -1);
  });

  test('a count sends the difference, and nothing when it matches', () async {
    await RecordStock(stock).counted('p', counted: 0.3, inStock: 0.1);
    await RecordStock(stock).counted('p', counted: 5, inStock: 9);
    await RecordStock(stock).counted('p', counted: 5, inStock: 5);
    expect(stock.recorded.map((StockChange c) => c.change), <double>[0.2, -4]);
    expect(stock.recorded.last.reason, StockReason.adjustment);
  });

  test('a style with sizes is not counted twice; the lowest comes first', () async {
    final StockCubit c = cubit();
    await c.load();
    final StockLoaded s = c.state as StockLoaded;
    expect(s.counted.map((Product p) => p.id), <String>['m', 'l', 'tea', 'milk']);
    expect(s.low.map((Product p) => p.id), <String>['tea', 'l']);
    expect((s.out, s.people['u']), (1, 'Mona'));
    await c.close();
  });

  testWidgets('receive from the reorder list; an error keeps the sheet and the number', (WidgetTester tester) async {
    await openPage(tester);
    await _save(tester, 'stock_dark_en');
    expect(t('Mona'), findsWidgets);
    await tap(tester, find.text('Receive').first);
    stock.fails = const NetworkFailure();
    await tester.enterText(find.byType(EditableText).first, '٢٤');
    await tester.pumpAndSettle();
    expect(t('Stock will be 24'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    await _save(tester, 'stock_record_dark_en');
    stock.fails = null;
    await tap(tester, find.text('Save'));
    expect((stock.recorded.single.productId, stock.recorded.single.change, stock.recorded.single.reason),
        ('tea', 24, StockReason.purchase));
    expect(find.text('Stock updated'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('pick a size, count it; a service cannot be counted', (WidgetTester tester) async {
    await openPage(tester);
    await tap(tester, find.byTooltip('Record stock'));
    await tap(tester, find.text('Choose a product'));
    await tap(tester, t('Delivery').last);
    expect(t('is not counted'), findsOneWidget);
    await tap(tester, t('Delivery').last);
    await tap(tester, find.descendant(of: find.byType(ListView), matching: t('Shirt')).first);
    await tap(tester, t('L').hitTestable().last);
    expect(t('In stock now: 2'), findsOneWidget);
    await tap(tester, find.text('Count correction').last);
    await tester.enterText(find.byType(EditableText).hitTestable().first, '2');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(t('The count matches'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).hitTestable().first, '5');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect((stock.recorded.single.productId, stock.recorded.single.change), ('l', 3));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('goods with an expiry date ask for it, and an expired batch is written off', (WidgetTester tester) async {
    await openPage(tester, mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'stock_light_ar');
    await tap(tester, find.text('شطب'));
    await tap(tester, find.text('شطب').last);
    expect(stock.gone, <String>['b1']);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tap(
        tester,
        find.byType(IconButton).evaluate().isEmpty
            ? find.byIcon(Icons.add_rounded)
            : find.byIcon(Icons.add_rounded).first);
    await tap(tester, find.byIcon(Icons.inventory_2_outlined).last);
    await tap(tester, t('Fresh milk').last);
    await tester.enterText(find.byType(EditableText).hitTestable().first, '6');
    await tester.pumpAndSettle();
    await tap(tester, find.text('حفظ'));
    expect(stock.received, isEmpty);
    await _save(tester, 'stock_batch_light_ar');
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });

  testWidgets('people who may only read get no buttons', (WidgetTester tester) async {
    workspace.write = false;
    await openPage(tester);
    expect(find.text('Receive'), findsNothing);
    expect(find.text('Write off'), findsNothing);
    expect(find.byTooltip('Record stock'), findsNothing);
  });

  testWidgets('a product shows its real history and the new number after a delivery', (WidgetTester tester) async {
    await _pump(tester, ProductDetailPage(productId: 'tea', product: _p('tea', 'Mint tea', 0)));
    expect(t('Monday delivery'), findsOneWidget);
    await _save(tester, 'stock_product_dark_en');
    await tap(tester, find.text('Record stock'));
    await tester.enterText(find.byType(EditableText).first, '24');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(t('24'), findsWidgets);
    expect(stock.recorded.single.change, 24);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  for (final (ThemeMode mode, String lang) in <(ThemeMode, String)>[(ThemeMode.dark, 'en'), (ThemeMode.light, 'ar')]) {
    testWidgets('the manager reviews the cashiers ($lang)', (WidgetTester tester) async {
      final CashierReviewCubit c = CashierReviewCubit(GetCashierReview(_Pos()), GetNotifications(_News()));
      unawaited(c.load());
      addTearDown(c.close);
      await _pump(tester, CashierReviewPage.buildForTest(c), mode: mode, lang: lang);
      expect(t('Mona'), findsWidgets);
      // The real drawers, not the news about them.
      expect(t('19.20'), findsNothing);
      expect(t('EGP 20'), findsOneWidget);
      expect(t(lang == 'en' ? 'Invoice opened' : 'فُتحت'), findsNothing);
      expect(t(lang == 'en' ? 'Open now' : 'مفتوح الآن'), findsOneWidget);
      expect(t('RET-1'), findsOneWidget);
      await _save(tester, 'review_${mode.name}_$lang');
      await tap(tester, find.text(lang == 'en' ? '7 days' : '7 أيام'));
      expect(c.period, ReviewPeriod.week);
    });
  }

  testWidgets('large text fits: stock and review', (WidgetTester tester) async {
    final StockCubit c = cubit();
    unawaited(c.load());
    addTearDown(c.close);
    await _pump(tester, StockPage.buildForTest(c), text: 1.5);
    await tap(tester, find.text('Receive').first);
    expect(tester.takeException(), isNull);
    final CashierReviewCubit r = CashierReviewCubit(GetCashierReview(_Pos()), GetNotifications(_News()));
    unawaited(r.load());
    addTearDown(r.close);
    await _pump(tester, CashierReviewPage.buildForTest(r), text: 1.5);
    expect(tester.takeException(), isNull);
  });
}
