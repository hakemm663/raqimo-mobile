import 'dart:async';

// ignore_for_file: avoid_print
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
import 'package:raqimo/features/pos/data/models/cashier_review_model.dart';
import 'package:raqimo/features/pos/data/models/pos_sale_model.dart';
import 'package:raqimo/features/pos/data/models/pos_shift_model.dart';
import 'package:raqimo/features/pos/data/models/sale_receipt_model.dart';
import 'package:raqimo/features/pos/domain/entities/cart.dart';
import 'package:raqimo/features/pos/domain/entities/cashier_review.dart';
import 'package:raqimo/features/pos/domain/entities/pos_sale.dart';
import 'package:raqimo/features/pos/domain/entities/pos_shift.dart';
import 'package:raqimo/features/pos/domain/entities/sale_receipt.dart';
import 'package:raqimo/features/pos/domain/repositories/held_sales_store.dart';
import 'package:raqimo/features/pos/domain/repositories/pos_repository.dart';
import 'package:raqimo/features/pos/domain/usecases/pos_usecases.dart';
import 'package:raqimo/features/pos/presentation/cubit/cart_cubit.dart';
import 'package:raqimo/features/pos/presentation/cubit/pos_sale_cubit.dart';
import 'package:raqimo/features/pos/presentation/cubit/pos_sale_state.dart';
import 'package:raqimo/features/pos/presentation/cubit/pos_shift_cubit.dart';
import 'package:raqimo/features/pos/presentation/cubit/returns_cubit.dart';
import 'package:raqimo/features/pos/presentation/pages/cashier_page.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

Product _p(String id, String name, double price,
        {String? parent, String? label, String? sku, double? stock, String? group}) =>
    Product(
      id: id,
      name: name,
      unit: 'piece',
      unitPrice: price,
      isActive: true,
      timesSold: 0,
      totalQty: 0,
      totalRevenue: 0,
      parentId: parent,
      variantLabel: label,
      sku: sku,
      trackStock: stock != null,
      stockQty: stock,
      collection: group,
      lowStockThreshold: 5,
    );

final List<Product> _shop = <Product>[
  _p('lemon', 'Fresh Lemon', 250, group: 'Citrus'),
  _p('l15', 'Fresh Lemon', 250, parent: 'lemon', label: '15 kg carton', sku: '6221000000015', stock: 1),
  _p('l14', 'Fresh Lemon', 235, parent: 'lemon', label: '14 kg tray', sku: '6221000000014', stock: 299),
  _p('orange', 'Fresh Orange', 200, stock: 3, group: 'Citrus'),
  _p('tea', 'Mint tea', 40, sku: 'TEA-1', group: 'Drinks'),
  _p('jam', 'Fig jam', 90, stock: 0),
];

class _Products implements ProductRepository {
  @override
  Future<Either<Failure, ({List<Product> products, int total})>> getProducts(
          {String? search, bool activeOnly = true, int? limit, int? offset}) async =>
      right((products: _shop.skip(offset ?? 0).toList(), total: _shop.length));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// VAT 14%, like a registered shop in Egypt.
class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(
            businessId: 'b', businessName: 'Sample Store', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  double get defaultVatRate => 14;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Held implements HeldSalesStore {
  List<HeldSale> saved = <HeldSale>[];
  @override
  Future<List<HeldSale>> read() async => saved;
  @override
  // Through JSON, as on the phone.
  Future<void> write(List<HeldSale> s) async =>
      saved = <HeldSale>[for (final HeldSale h in s) HeldSale.fromJson(h.toJson())];
}

/// An owner: may open invoices.
class _Workspace extends Cubit<OsState<WorkspaceSnapshot>> with Fake implements WorkspaceCubit {
  _Workspace()
      : super(const OsLoaded<WorkspaceSnapshot>((
          access: WorkspaceAccess(
              role: WorkRole.owner,
              businessName: 'Demo',
              modules: <String>{'invoices'},
              writable: <String>{'invoices'}),
          today: TodayCounters(<String, int>{}),
        )));
}

class _Pos implements PosRepository {
  PosShift? shift = PosShift(
      id: 's',
      openingCash: 500,
      openedAt: DateTime(2026, 12, 25, 9),
      cashSales: 319.2,
      salesCount: 2,
      byMethod: const <String, double>{'cash': 319.2, 'card': 100},
      expectedCash: 819.2);
  Failure? billFails;
  Failure? orderFails;
  final List<String> keys = <String>[];
  Failure? openFails;
  bool billed = false;
  int orders = 0, bills = 0;
  PosSaleParams? sold;
  PosReturnParams? returned;
  PosExchangeParams? exchanged;

  @override
  Future<Either<Failure, PosShift?>> getCurrentShift() async => right(shift);
  @override
  Future<Either<Failure, PosShift>> openShift(double c) async => openFails != null
      ? left(openFails!)
      : right(shift = PosShift(id: 's', openingCash: c, openedAt: DateTime(2026, 12, 25, 9)));
  @override
  Future<Either<Failure, PosShift>> closeShift(double counted, {String? notes}) async => right(PosShift(
      id: 's',
      openingCash: 500,
      openedAt: shift!.openedAt,
      closedAt: DateTime(2026, 12, 25, 17),
      countedCash: counted,
      expectedCash: 819.2,
      difference: money2(counted - 819.2),
      cashSales: 319.2,
      salesCount: 2));
  @override
  Future<Either<Failure, String>> createPosOrder(PosSaleParams p, {required String clientKey}) async {
    keys.add(clientKey);
    sold = p;
    if (orderFails case final Failure f) return left(f);
    orders++;
    return right('o$orders');
  }

  @override
  Future<Either<Failure, PosSale>> checkoutPosOrder(String id, PosSaleParams p) async {
    bills++;
    if (billFails case final Failure f) return left(f);
    billed = true;
    return right(PosSale(
        id: id,
        items: const <PosSaleItem>[],
        total: 0,
        currency: 'EGP',
        createdAt: DateTime(2026),
        receipt: CheckoutReceipt(invoiceId: 'i', orderNumber: '', total: 0, currency: 'EGP', paid: !p.payLater)));
  }

  @override
  Future<Either<Failure, SaleReceipt>> getReceipt(String id) async => right(saleReceiptFromJson(<String, dynamic>{
        'business': <String, dynamic>{
          'name': 'Sample Store',
          'nameAr': 'متجر تجريبي',
          'address': 'Cairo',
          'phone': '0100 000 0000',
          'taxNumber': '100-200-300'
        },
        'orderNumber': 'ORD-7',
        'invoiceNumber': billed ? 'INV-2026-0007' : null,
        'issuedAt': '2026-12-25T10:00:00Z',
        'currency': 'EGP',
        'subtotal': 280,
        'discount': 28,
        'vatRate': 14,
        'vatAmount': 35.28,
        'total': 287.28,
        'payments': <dynamic>[
          <String, dynamic>{'method': 'cash', 'amount': 287.28}
        ],
        'items': <dynamic>[
          <String, dynamic>{'description': 'Mint tea', 'quantity': 2, 'lineTotal': 80},
          <String, dynamic>{'description': 'Fresh Orange', 'quantity': 1, 'lineTotal': 200},
        ],
      }));
  @override
  Future<Either<Failure, ReturnLookup?>> lookupReturn(String code) async => right(code != 'INV-1' ? null : _lookup);
  @override
  Future<Either<Failure, PosReturn>> recordReturn(PosReturnParams p) async {
    returned = p;
    return right(PosReturn(
        id: 'r',
        returnNumber: 'RET-2026-0001',
        kind: 'refund',
        createdAt: DateTime(2026, 12, 25),
        orderNumber: 'ORD-1',
        invoiceNumber: 'INV-1',
        currency: 'EGP',
        vatRate: 14,
        subtotal: 90,
        vatAmount: 12.6,
        total: 102.6,
        refunded: 102.6,
        refundMethod: p.method,
        creditApplied: 0,
        items: const <PosReturnItemLine>[]));
  }

  @override
  Future<Either<Failure, PosExchange>> recordExchange(PosExchangeParams p) async {
    exchanged = p;
    billed = true;
    final PosReturn r =
        (await recordReturn(PosReturnParams(orderId: p.returnOrderId, lines: p.lines, method: p.method))).toNullable()!;
    return right(PosExchange(posReturn: r, invoiceId: 'i', total: 45.6, creditApplied: 45.6, due: 0, refund: 57));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Two items at 100, 10% off, 14% VAT: 205.20 paid.
final ReturnLookupModel _lookup = ReturnLookupModel.fromJson(<String, dynamic>{
  'orderId': 'old',
  'orderNumber': 'ORD-1',
  'invoiceNumber': 'INV-1',
  'invoiceStatus': 'paid',
  'issuedAt': '2026-12-20T10:00:00Z',
  'currency': 'EGP',
  'vatRate': 14,
  'subtotal': 200,
  'discount': 20,
  'total': 205.2,
  'returnedTotal': 0,
  'lines': <dynamic>[
    <String, dynamic>{
      'orderItemId': 'line',
      'description': 'Olive oil',
      'quantity': 2,
      'unitPrice': 100,
      'returned': 0,
      'vatRate': 14
    }
  ],
});

PosSaleCubit _sale(_Pos r) => PosSaleCubit(CreatePosOrder(r), CheckoutPosOrder(r), RecordExchange(r), GetPosReceipt(r));

Future<void> _pump(WidgetTester tester, _Pos pos,
    {_Held? held, ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2;
  addTearDown(tester.view.reset);
  final _Held store = held ?? _Held();
  final GetIt g = GetIt.instance;
  if (g.isRegistered<ReturnsCubit>()) await g.unregister<ReturnsCubit>();
  g.registerFactory(() => ReturnsCubit(LookupReturn(pos), RecordReturn(pos)));
  final PosShiftCubit shift = PosShiftCubit(GetCurrentShift(pos), OpenShift(pos), CloseShift(pos));
  unawaited(shift.load());
  final PosSaleCubit sale = _sale(pos);
  final CartCubit cart = CartCubit(ReadHeldSales(store), SaveHeldSales(store));
  unawaited(cart.load());
  addTearDown(shift.close);
  addTearDown(sale.close);
  addTearDown(cart.close);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: BlocProvider<WorkspaceCubit>(
        create: (_) => _Workspace(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
          darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
          themeMode: mode,
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          // A tab has a navigator of its own, as in the real shell.
          home: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => CashierPage.buildForTest(shift: shift, sale: sale, cart: cart)),
          ),
        )),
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
  setUpAll(() async {
    await _loadFonts();
    GetIt.instance
      ..registerSingleton<GetCatalog>(GetCatalog(_Products()))
      ..registerSingleton<BusinessContextCubit>(_Business());
  });
  tearDownAll(GetIt.instance.reset);

  Finder t(String s) => find.textContaining(s);
  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  group('the bill is what the database will invoice', () {
    ({double amount, double? vatRate}) line(double a, [double? v]) => (amount: a, vatRate: v);
    test('VAT goes on after the discount', () {
      final Bill b = Bill.of([line(280)], businessVat: 14, discount: 28);
      expect((b.vat, b.total), (35.28, 287.28));
    });
    test('a product with its own VAT keeps it', () {
      final Bill b = Bill.of([line(100, 0), line(100)], businessVat: 14, discount: 20);
      expect((b.vatMixed, b.vat, b.total), (true, 12.6, 192.6));
      expect(Bill.of([line(100, 14)], businessVat: 14).vatMixed, isFalse);
    });
    test('a discount never passes the subtotal, and cents round up from half', () {
      expect(Bill.of([line(50)], businessVat: 14, discount: 80).total, 0);
      expect(Bill.of([line(0.25)], businessVat: 14).total, 0.29);
      expect(money2(1.005), 1.01);
    });
    test('change is unknown until the cash covers the price', () {
      expect(changeFor(287.28, 200), isNull);
      expect(changeFor(287.28, 300), 12.72);
    });
  });

  test('the cart stops at the stock, and a returned item is worth what was paid for it', () {
    Cart c = const Cart().add(CartLine.of(_shop[3]))!;
    c = c.setQuantity(0, 9);
    expect(c.count, 3);
    expect(c.add(CartLine.of(_shop[3])), isNull);
    expect(c.setQuantity(0, 0).isEmpty, isTrue);
    expect(_lookup.valueOf(<String, int>{'line': 1}), 102.6);
    expect(_lookup.valueOf(<String, int>{'line': 2}), 205.2);
  });

  group('a dropped connection', () {
    test('never bills twice: the retry finds the invoice', () async {
      final _Pos pos = _Pos()..billFails = const NetworkFailure();
      final PosSaleCubit c = _sale(pos);
      const PosSaleParams p = PosSaleParams(items: <Never>[], paymentMethod: 'cash');
      await c.sell(p);
      expect(c.state, isA<PosSalePaymentUnconfirmed>());
      await c.sell(p); // a second tap must not lose the first sale
      expect(c.state, isA<PosSalePaymentUnconfirmed>());
      pos.billed = true; // the first try did reach the server
      await c.retryCheckout();
      expect((c.state as PosSaleSuccess).receipt!.invoiceNumber, 'INV-2026-0007');
      expect((pos.orders, pos.bills), (1, 1));
      await c.close();
    });
    test('bills the same order when the first try was lost', () async {
      final _Pos pos = _Pos()..billFails = const NetworkFailure();
      final PosSaleCubit c = _sale(pos);
      await c.sell(const PosSaleParams(items: <Never>[], paymentMethod: 'cash'));
      pos.billFails = null;
      await c.retryCheckout();
      expect(c.state, isA<PosSaleSuccess>());
      expect((pos.orders, pos.bills), (1, 2));
      await c.close();
    });
    test('while the order was made asks again with the same key', () async {
      final _Pos pos = _Pos()..orderFails = const NetworkFailure();
      final PosSaleCubit c = _sale(pos);
      const PosSaleParams p = PosSaleParams(items: <Never>[], paymentMethod: 'cash');
      await c.sell(p);
      expect((c.state as PosSalePaymentUnconfirmed).orderId, isNull);
      pos.orderFails = null;
      await c.retryCheckout();
      expect(c.state, isA<PosSaleSuccess>());
      expect(pos.keys, hasLength(2));
      expect(pos.keys.toSet(), hasLength(1));
      // The next customer with the same basket is a new sale.
      await c.sell(p);
      expect(pos.keys.toSet(), hasLength(2));
      await c.close();
    });
  });

  group('a refused checkout', () {
    const PosSaleParams p = PosSaleParams(items: <Never>[], paymentMethod: 'cash');
    test('is tried again on the same order, also with another way to pay', () async {
      final _Pos pos = _Pos()..billFails = const ServerFailure(code: 'stock_held', userMessage: 'x');
      final PosSaleCubit c = _sale(pos);
      await c.sell(p);
      expect(c.state, isA<PosSaleError>());
      pos.billFails = null;
      await c.sell(const PosSaleParams(items: <Never>[], paymentMethod: 'card'));
      expect(c.state, isA<PosSaleSuccess>());
      expect((pos.orders, pos.bills), (1, 2));
      await c.close();
    });
    test('does not lend its order to another basket', () async {
      final _Pos pos = _Pos()..billFails = const ServerFailure(code: 'stock_held', userMessage: 'x');
      final PosSaleCubit c = _sale(pos);
      await c.sell(p);
      await c.sell(const PosSaleParams(items: <Never>[], paymentMethod: 'cash', customerId: 'c2'));
      expect(pos.orders, 2);
      await c.close();
    });
  });

  test('a shift without its opening cash is an error, never 0', () {
    expect(() => PosShiftModel.fromJson(const <String, dynamic>{'id': 's', 'openedAt': '2026-12-25T08:00:00Z'}),
        throwsFormatException);
  });

  test('the manager sees money received by cashier, without exchange credit', () {
    Map<String, dynamic> order(String id, String by, String invoice, {String status = 'delivered'}) =>
        <String, dynamic>{
          'id': id,
          'order_number': id,
          'status': status,
          'created_by': by,
          'invoice_id': invoice,
          'total': 100,
          'created_at': '2026-12-25T10:00:00Z',
          'items': <dynamic>[]
        };
    Map<String, dynamic> pay(String invoice, String method, double amount, {String? ref, String status = 'paid'}) =>
        <String, dynamic>{
          'invoice_id': invoice,
          'method': method,
          'amount': amount,
          'reference': ref,
          'invoice': <String, dynamic>{'status': status}
        };
    final CashierReview r = cashierReviewFromJson(
      orders: <dynamic>[
        order('a', 'u1', 'i1'),
        order('b', 'u1', 'i2'),
        order('c', 'u2', 'i3'),
        order('d', 'u2', 'i4', status: 'cancelled'),
        order('e', 'u2', 'i5')
      ],
      payments: <dynamic>[
        pay('i1', 'cash', 114),
        pay('i2', 'other', 60, ref: 'RET-2026-0001'),
        pay('i2', 'card', 54),
        pay('i4', 'cash', 114, status: 'void'),
        pay('elsewhere', 'cash', 999),
      ],
      members: <dynamic>[
        <String, dynamic>{'userId': 'u1', 'fullName': 'Mona'}
      ],
    );
    expect((r.taken, r.count, r.unpaid), (168, 4, 2));
    expect((r.cashiers.first.name, r.cashiers.first.taken, r.cashiers.first.cash), ('Mona', 168, 114));
    expect(r.cashiers.last.name, isNull);
  });

  testWidgets('opening a shift that fails says why and keeps the amount', (WidgetTester tester) async {
    final _Pos pos = _Pos()
      ..shift = null
      ..openFails = const NetworkFailure();
    await _pump(tester, pos, mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'till_open_light_ar');
    await tester.enterText(find.byType(EditableText), '٥٠٠');
    await tap(tester, t('افتح الوردية'));
    expect(find.text('500'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    pos.openFails = null;
    await tap(tester, t('افتح الوردية'));
    expect(pos.shift!.openingCash, 500);
    expect(t('Mint tea'), findsOneWidget);
  });

  testWidgets('sell: code, size, discount, cash, change, receipt', (WidgetTester tester) async {
    final _Pos pos = _Pos();
    await _pump(tester, pos);
    await _save(tester, 'till_grid_dark_en');
    Future<void> type(String code) async {
      await tester.enterText(find.byType(EditableText).first, code);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
    }

    await type('6221000000015');
    await type('6221000000015');
    expect(t('no more in stock'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tap(tester, find.byKey(const Key('cartBar')));
    await tap(tester, find.bySemanticsLabel('One less'));
    expect(t('Current sale'), findsNothing); // the last line closes the sheet

    await type('TEA-1');
    await type('TEA-1');
    await tap(tester, t('Fresh Orange'));
    await tap(tester, find.byKey(const Key('cartBar')));
    await tap(tester, t('Add a discount'));
    await tester.enterText(find.byType(EditableText).at(1), '10');
    await tester.pumpAndSettle();
    expect(t('287.28'), findsWidgets);
    final Finder cash = find.byType(EditableText).last;
    await tester.ensureVisible(cash);
    await tester.enterText(cash, '200');
    await tester.pumpAndSettle();
    expect(t('Not enough'), findsOneWidget);
    await tap(tester, t('Charge & finish'));
    expect(pos.orders, 0);
    await tester.enterText(cash, '300');
    await tester.pumpAndSettle();
    await _save(tester, 'till_sale_dark_en');
    expect(t('12.72'), findsOneWidget);
    await tap(tester, t('Charge & finish'));
    expect((pos.sold!.discount, pos.sold!.items.length), (28, 2));
    expect(t('INV-2026-0007'), findsWidgets);
    expect(t('Change to give'), findsOneWidget);
    await _save(tester, 'till_done_dark_en');
    await tap(tester, t('New Sale'));
    expect(find.byKey(const Key('cartBar')), findsNothing);
  });

  testWidgets('a held sale survives and comes back; a group filters', (WidgetTester tester) async {
    final _Held held = _Held();
    await _pump(tester, _Pos(), held: held, mode: ThemeMode.light, lang: 'ar');
    await tap(tester, find.text('Drinks'));
    expect(t('Fresh Orange'), findsNothing);
    await tap(tester, t('Mint tea'));
    await tap(tester, find.byKey(const Key('cartBar')));
    await _save(tester, 'till_sale_light_ar');
    await tap(tester, find.text('تعليق'));
    expect(held.saved.single.cart.lines.single.productId, 'tea');
    expect(find.byKey(const Key('cartBar')), findsNothing);
    await tap(tester, t('المعلقة'));
    await tap(tester, t('Mint tea').last);
    expect(held.saved, isEmpty);
    expect(find.byKey(const Key('cartBar')), findsOneWidget);
  });

  testWidgets('refund from the original receipt', (WidgetTester tester) async {
    final _Pos pos = _Pos();
    await _pump(tester, pos, mode: ThemeMode.light);
    await tap(tester, find.text('Returns'));
    await tester.enterText(find.byType(EditableText).last, 'nope');
    await tap(tester, find.text('Find the sale'));
    expect(t('No sale has this number'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'INV-1');
    await tap(tester, find.text('Find the sale'));
    await tap(tester, find.bySemanticsLabel('One more'));
    await _save(tester, 'till_return_light_en');
    await tap(tester, t('Refund EGP 102.60').evaluate().isEmpty ? t('Refund ').last : t('Refund EGP 102.60'));
    expect(pos.returned!.lines.single, (orderItemId: 'line', quantity: 1));
    expect(t('RET-2026-0001'), findsWidgets);
  });

  testWidgets('exchange: the credit pays, the rest goes back', (WidgetTester tester) async {
    final _Pos pos = _Pos();
    await _pump(tester, pos);
    await tap(tester, find.text('Returns'));
    await tester.enterText(find.byType(EditableText).last, 'INV-1');
    await tap(tester, find.text('Find the sale'));
    await tap(tester, find.bySemanticsLabel('One more'));
    await tap(tester, find.text('Exchange for other items'));
    expect(t('Exchange credit'), findsOneWidget);
    await tap(tester, t('Mint tea'));
    await tap(tester, find.byKey(const Key('cartBar')));
    await _save(tester, 'till_exchange_dark_en');
    await tap(tester, t('Exchange & give back'));
    expect((pos.exchanged!.returnOrderId, pos.exchanged!.newOrderId, pos.bills), ('old', 'o1', 0));
    expect(t('57'), findsWidgets);
  });

  testWidgets('closing the shift shows the difference', (WidgetTester tester) async {
    await _pump(tester, _Pos());
    await tap(tester, find.text('Shift & drawer'));
    await tester.enterText(find.byType(EditableText).at(1), '800');
    await tester.pumpAndSettle();
    expect(t('Short by'), findsOneWidget);
    await _save(tester, 'till_shift_dark_en');
    await tap(tester, find.text('Close Shift'));
    expect(find.text('Shift closed'), findsOneWidget);
    expect(t('Your manager has been told'), findsOneWidget);
  });

  testWidgets('large text fits: grid, sale, shift', (WidgetTester tester) async {
    await _pump(tester, _Pos(), text: 1.5);
    await tap(tester, t('Fresh Orange').first);
    await tap(tester, find.byKey(const Key('cartBar')));
    Navigator.of(tester.element(t('Subtotal'))).pop();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Shift & drawer'));
    expect(tester.takeException(), isNull);
  });
}
