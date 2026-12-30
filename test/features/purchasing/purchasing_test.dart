import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/products/domain/catalog.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/purchasing/data/purchasing_repository_impl.dart';
import 'package:raqimo/features/purchasing/domain/purchasing.dart';
import 'package:raqimo/features/purchasing/domain/purchasing_repository.dart';
import 'package:raqimo/features/purchasing/domain/purchasing_usecases.dart';
import 'package:raqimo/features/purchasing/presentation/widgets/count_field.dart';
import 'package:raqimo/features/purchasing/purchasing_di.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

/// The server: ten chairs and four tables are ordered, and stock counts a
/// delivery once for each key, as `po_receive` does.
class _Server extends Fake implements BackendApiClient {
  String status = 'sent';
  final Map<String, double> received = <String, double>{'i1': 0, 'i2': 0};
  final Map<String, double> rejected = <String, double>{'i1': 0, 'i2': 0};
  final Set<String> keys = <String>{};
  final List<(String, Object?)> sent = <(String, Object?)>[];
  bool loseAnswer = false;
  bool lowStock = true;
  BackendApiException? refuse;

  _Json get order => <String, dynamic>{
        'id': 'po1', 'number': 'PO-7', 'status': status, 'currency_code': 'EGP', 'reason': null, //
        'expected_date': '2026-12-01', 'created_at': '2026-11-20T10:00:00Z',
        'supplier': <String, dynamic>{'id': 's1', 'name': 'Nile Wood', 'phone': '01000000000', 'email': null},
        'items': <_Json>[
          for (final (String id, String name, int qty, num cost) in <(String, String, int, num)>[
            ('i1', 'Oak chair', 10, 250),
            ('i2', 'Oak table', 4, 900.5),
          ])
            <String, dynamic>{
              'id': id, 'product_id': 'p-$id', 'description': name, 'quantity': qty, 'unit_cost': cost, //
              'received_qty': received[id], 'rejected_qty': rejected[id], 'line_total': qty * cost,
            },
        ],
        'receipts': <_Json>[
          for (final String _ in keys)
            <String, dynamic>{
              'created_at': '2026-12-02T09:00:00Z',
              'lines': <_Json>[
                <String, dynamic>{'itemId': 'i1', 'received': 8, 'rejected': 2}
              ],
            },
        ],
      };

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async => switch (path) {
        '/supply/suggestions' => <_Json>[
            if (lowStock) ...<_Json>[
              <String, dynamic>{
                'product_id': 'p-i1', 'name': 'Oak chair', 'on_hand': 5, 'held': 2, 'on_order': 0, 'sold_28d': 42, //
                'per_day': 1.5, 'days_left': 2.0, 'supplier_id': 's1', 'supplier_name': 'Nile Wood', 'unit_cost': 250,
                'lead_days': 3, 'suggested_qty': 23, 'order_by': '2026-12-30',
              },
              <String, dynamic>{
                'product_id': 'p9', 'name': 'Lamp', 'on_hand': 1, 'held': 0, 'on_order': 0, 'sold_28d': 0, //
                'per_day': 0, 'days_left': null, 'supplier_id': null, 'supplier_name': null, 'unit_cost': null,
                'lead_days': 3, 'suggested_qty': 9, 'order_by': '2026-12-30',
              },
            ],
          ],
        '/supply/orders' => <_Json>[order],
        '/supply/suppliers/s1' => <String, dynamic>{
            'id': 's1', 'name': 'Nile Wood', 'phone': '01000000000', 'contact_name': 'Hany', //
            'payment_terms': 'Cash on delivery',
            'products': <_Json>[
              <String, dynamic>{
                'product_id': 'p-i1', 'unit_cost': '250.00', 'lead_days': 3, //
                'product': <String, dynamic>{'id': 'p-i1', 'name': 'Oak chair'},
              },
            ],
          },
        _ => order,
      };

  @override
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 1000}) async => <_Json>[
        <String, dynamic>{'id': 's1', 'name': 'Nile Wood', 'phone': '01000000000', 'contact_name': 'Hany'},
      ];

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    sent.add((path, body));
    if (refuse case final BackendApiException e) throw e;
    final _Json b = body! as _Json;
    if (path.endsWith('/status')) {
      status = b['status'] as String;
      return order;
    }
    if (!path.endsWith('/receive')) return order;
    final bool again = !keys.add(b['key'] as String);
    if (!again) {
      for (final _Json l in b['lines'] as List<_Json>) {
        received.update(l['itemId'] as String, (double v) => v + (l['received'] as double));
        rejected.update(l['itemId'] as String, (double v) => v + (l['rejected'] as double));
      }
      status = received['i1'] == 10 && received['i2'] == 4 ? 'received' : 'part_received';
    }
    if (loseAnswer) throw const BackendApiException(0, 'gone', isNetwork: true);
    return <String, dynamic>{'id': 'po1', 'status': status, if (again) 'deduped': true, 'order': order};
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async => right(WorkspaceAccess(
      role: role,
      businessName: 'Oak',
      modules: const <String>{'purchasing'},
      writable: role == WorkRole.accountant ? const <String>{} : const <String>{'purchasing'}));
}

class _Products extends Fake implements GetCatalog {
  Set<String> batches = <String>{};
  @override
  Future<Either<Failure, Catalog>> call() async => right(Catalog(<Product>[
        for (final String id in batches)
          Product(
              id: id,
              name: id,
              unitPrice: 1,
              isActive: true,
              timesSold: 0,
              totalQty: 0,
              totalRevenue: 0,
              trackBatches: true),
      ]));
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Oak', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  final GetIt g = GetIt.instance;
  late _Server server;
  late _Access access;
  late _Products products;

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() async {
    await g.reset();
    server = _Server();
    access = _Access();
    products = _Products();
    g
      ..registerSingleton<PurchasingRepository>(PurchasingRepositoryImpl(server))
      ..registerSingleton<GetWorkspaceAccess>(access)
      ..registerSingleton<GetCatalog>(products)
      ..registerSingleton<BusinessContextCubit>(_Business());
    registerPurchasingUseCases(g);
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(g.reset);

  Widget app(String at, {String lang = 'en', bool dark = false, double text = 1}) {
    setNumberLanguage(lang);
    return routedScreen(GoRouter(initialLocation: at, routes: sellRoutes), lang: lang, dark: dark, text: text);
  }

  Future<void> open(WidgetTester tester, String at) async {
    phone(tester, const Size(390, 1700));
    await tester.pumpWidget(app(at));
    await tester.pumpAndSettle();
  }

  _Json lastBody() => server.sent.last.$2! as _Json;

  test('a try without an answer keeps its key, also with other numbers', () async {
    final ReceivePurchase receive = g<ReceivePurchase>();
    server.loseAnswer = true;
    expect((await receive('po1', const <ReceiveLine>[ReceiveLine(itemId: 'i1', good: 8, bad: 2)])).isLeft(), isTrue);
    server.loseAnswer = false;
    final Received again =
        (await receive('po1', const <ReceiveLine>[ReceiveLine(itemId: 'i1', good: 7, bad: 2)])).toNullable()!;
    expect(again.again, isTrue);
    expect(server.received['i1'], 8, reason: 'added once');
    // The next delivery is a new one.
    final Received rest =
        (await receive('po1', const <ReceiveLine>[ReceiveLine(itemId: 'i1', good: 2, bad: 0)])).toNullable()!;
    expect((rest.again, server.received['i1'], server.keys.length), (false, 10, 2));
  });

  test('a refused delivery is a new one the next time', () async {
    final ReceivePurchase receive = g<ReceivePurchase>();
    const List<ReceiveLine> lines = <ReceiveLine>[ReceiveLine(itemId: 'i1', good: 1, bad: 0)];
    server.refuse = const BackendApiException(400, 'Add the expiry date of "Oak chair".');
    await receive('po1', lines);
    final Object? first = lastBody()['key'];
    server.refuse = null;
    await receive('po1', lines);
    expect(lastBody()['key'], isNot(first));
  });

  testWidgets('part arrives today and the rest tomorrow', (WidgetTester tester) async {
    await open(tester, '/purchasing/po1');
    expect(find.text('Late since Dec 1, 2026'), findsOneWidget);
    await tester.tap(find.text('Count what arrived'));
    await tester.pumpAndSettle();
    expect(find.text('Add 14 to stock'), findsOneWidget);
    // Two chairs are broken: eight are good. No table came.
    await tester.tap(find.byTooltip('Damaged: More').first);
    await tester.tap(find.byTooltip('Damaged: More').first);
    await tester.pump();
    await tester.enterText(
        find.descendant(of: find.byType(CountField).at(2), matching: find.byType(EditableText)), '0');
    await tester.pump();
    expect(find.text('Add 8 to stock'), findsOneWidget);
    await tester.tap(find.text('Add 8 to stock'));
    await tester.pumpAndSettle();
    // The server refuses a line that says nothing, so the table is left out.
    expect(lastBody()['lines'], <_Json>[
      <String, dynamic>{'itemId': 'i1', 'received': 8.0, 'rejected': 2.0}
    ]);
    expect(find.text('Part arrived'), findsOneWidget);
    expect(find.text('8 of 10 arrived · 2 damaged'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.text('Count what arrived'));
    await tester.pumpAndSettle();
    expect(find.text('2 expected'), findsOneWidget);
    await tester.tap(find.text('Add 6 to stock'));
    await tester.pumpAndSettle();
    expect((server.status, server.received['i1'], server.received['i2']), ('received', 10, 4));
    expect(find.text('Count what arrived'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a lost answer is tried again without adding twice', (WidgetTester tester) async {
    await open(tester, '/purchasing/po1');
    await tester.tap(find.text('Count what arrived'));
    await tester.pumpAndSettle();
    server.loseAnswer = true;
    await tester.tap(find.text('Add 14 to stock'));
    await tester.pumpAndSettle();
    expect(find.text('No answer yet. Try again: it is counted only once.'), findsOneWidget);
    server.loseAnswer = false;
    await tester.tap(find.text('Add 14 to stock'));
    await tester.pumpAndSettle();
    expect(find.text('This delivery was already counted. Nothing was added twice.'), findsOneWidget);
    expect(server.received, <String, double>{'i1': 10, 'i2': 4});
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('more than ordered and a missing expiry date stay on the phone', (WidgetTester tester) async {
    products.batches = <String>{'p-i1'};
    await open(tester, '/purchasing/po1');
    await tester.tap(find.text('Count what arrived'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(of: find.byType(CountField).at(2), matching: find.byType(EditableText)), '5');
    await tester.pump();
    expect(find.text('More than you ordered. Add the extra in Stock.'), findsOneWidget);
    await tester.enterText(
        find.descendant(of: find.byType(CountField).at(2), matching: find.byType(EditableText)), '4');
    await tester.pump();
    await tester.tap(find.text('Add 14 to stock'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the expiry date.'), findsOneWidget);
    expect(server.sent, isEmpty);
  });

  testWidgets('staff prepares, a manager approves, an accountant only looks', (WidgetTester tester) async {
    server.status = 'draft';
    access.role = WorkRole.staff;
    await open(tester, '/purchasing/po1');
    expect(find.text('The owner or an admin approves it first.'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Cancel the order'), findsNothing);

    access.role = WorkRole.owner;
    await tester.pumpWidget(const SizedBox());
    await open(tester, '/purchasing/po1');
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as sent'), findsOneWidget);
    expect(find.text('Write to supplier'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    access.role = WorkRole.accountant;
    await tester.pumpWidget(const SizedBox());
    await open(tester, '/purchasing');
    expect(find.textContaining('Order 23'), findsNothing);
    expect(find.byTooltip('New purchase order'), findsNothing);
  });

  testWidgets('a suggestion becomes a draft', (WidgetTester tester) async {
    await open(tester, '/purchasing');
    expect(find.text('2 days left'), findsOneWidget);
    expect(find.text('3 free to sell · you sell about 2 a day'), findsOneWidget);
    expect(find.text('1 free to sell · no sales in the last 4 weeks'), findsOneWidget);
    await tester.tap(find.textContaining('Order 23'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save as a draft'));
    await tester.pumpAndSettle();
    final _Json body = lastBody();
    expect(body['supplierId'], 's1');
    expect(body['items'], <_Json>[
      <String, dynamic>{'productId': 'p-i1', 'description': 'Oak chair', 'quantity': 23.0, 'unitCost': 250.0}
    ]);
    // It opens the order that was made.
    expect(find.text('PO-7'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('nothing runs low', (WidgetTester tester) async {
    server.lowStock = false;
    await open(tester, '/purchasing');
    expect(find.text('Nothing to buy now'), findsOneWidget);
  });

  for (final (String lang, bool dark, Size size, double text) in <(String, bool, Size, double)>[
    ('en', true, const Size(390, 844), 1),
    ('ar', false, const Size(390, 844), 1),
    ('ar', true, const Size(320, 700), 1.6),
  ]) {
    testWidgets('pictures $lang ${size.width} $text', (WidgetTester tester) async {
      phone(tester, size);
      const Duration at = Duration(seconds: 1);
      Future<void> shoot(String name, String path) async {
        await tester.pumpWidget(const SizedBox());
        await shootFrame(tester, '${name}_${lang}_$text', app(path, lang: lang, dark: dark, text: text), at);
      }

      await shoot('buy', '/purchasing');
      await tester.tap(find.text(lang == 'ar' ? 'الأوامر' : 'Orders'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'orders_${lang}_$text');
      await shoot('order', '/purchasing/po1');
      await tester.tap(find.text(lang == 'ar' ? 'عدّ ما وصل' : 'Count what arrived'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'receive_${lang}_$text');
      expect(tester.takeException(), isNull);
    });
  }
}
