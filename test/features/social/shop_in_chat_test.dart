import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/orders/domain/entities/create_order_params.dart';
import 'package:raqimo/features/orders/domain/entities/order.dart';
import 'package:raqimo/features/orders/domain/repositories/orders_repository.dart';
import 'package:raqimo/features/orders/domain/usecases/order_usecases.dart';
import 'package:raqimo/features/products/domain/entities/product.dart';
import 'package:raqimo/features/products/domain/repositories/product_repository.dart';
import 'package:raqimo/features/products/domain/usecases/product_usecases.dart';
import 'package:raqimo/features/social/data/models/inbox_models.dart';
import 'package:raqimo/features/social/domain/entities/chat_card.dart';
import 'package:raqimo/features/social/domain/entities/inbox.dart';
import 'package:raqimo/features/social/domain/repositories/chat_draft_repository.dart';
import 'package:raqimo/features/social/domain/repositories/inbox_repository.dart';
import 'package:raqimo/features/social/presentation/pages/chat_page.dart';
import 'package:raqimo/features/social/social_di.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

Map<String, dynamic> _row(String id, String side, String kind, Map<String, dynamic>? payload,
        {String? body, int minute = 0}) =>
    <String, dynamic>{
      'id': id,
      'direction': side,
      'author': side == 'in' ? 'customer' : 'human',
      'kind': kind,
      'status': side == 'in' ? 'received' : 'read',
      'body': body,
      'payload': payload,
      'created_at': DateTime(2026, 12, 30, 12, minute).toUtc().toIso8601String(),
    };

final List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[
  _row(
      'ask',
      'in',
      'text',
      <String, dynamic>{
        'about': <String, dynamic>{
          'productId': 'p1',
          'name': 'Blue mug',
          'price': 120,
          'currency': 'EGP',
          'image': null
        }
      },
      body: 'Is it in stock?'),
  _row(
      'products',
      'out',
      'product',
      <String, dynamic>{
        'card': 'products',
        'currency': 'EGP',
        'text': 'These are in stock',
        'items': <Map<String, dynamic>>[
          <String, dynamic>{'productId': 'p1', 'name': 'Blue mug', 'price': 120},
          <String, dynamic>{'productId': 'p2', 'name': 'Tea pot with a long name', 'price': 450.5},
          <String, dynamic>{'productId': 'p3', 'name': 'Plate', 'price': null},
        ],
      },
      body: 'words for old apps',
      minute: 1),
  _row(
      'cart',
      'in',
      'order',
      <String, dynamic>{
        'card': 'cart',
        'currency': 'EGP',
        'total': 690.5,
        'note': 'Please wrap it',
        'lines': <Map<String, dynamic>>[
          <String, dynamic>{'productId': 'p1', 'name': 'Blue mug', 'qty': 2, 'price': 120, 'current': 130},
          <String, dynamic>{'productId': null, 'name': 'Tea pot', 'qty': 1, 'price': 450.5, 'current': null},
        ],
      },
      body: 'words',
      minute: 2),
  _row(
      'order',
      'out',
      'order',
      <String, dynamic>{
        'card': 'order',
        'orderId': 'o1',
        'number': 'ORD-1043',
        'status': 'dispatched',
        'total': 710.5,
        'currency': 'EGP',
        'url': 'https://example.test/i/x',
        'lines': <Map<String, dynamic>>[
          <String, dynamic>{'productId': 'p1', 'name': 'Blue mug', 'qty': 2, 'price': 130},
        ],
      },
      body: 'words',
      minute: 3),
];

class _Inbox implements InboxRepository {
  String platform = 'whatsapp';
  String? catalogue;
  List<Map<String, dynamic>> rows = _rows;
  final List<String> sent = <String>[];
  final List<String> keys = <String>[];
  Failure? fails;

  @override
  Future<Either<Failure, ChatThread>> getThread(String id, {DateTime? before}) async =>
      right(threadFromJson(<String, dynamic>{
        'id': id,
        'platform': platform,
        'status': 'open',
        'window_open': true,
        'display_name': 'Mona Adel',
        'customer_id': 'c1',
        'channel': <String, dynamic>{'name': 'Shop', 'catalog_id': catalogue},
        'messages': rows,
      }));
  @override
  Future<Either<Failure, InboxSetup>> getSetup() async =>
      right((connected: true, aiReady: false, broken: const <String>[]));
  @override
  Future<Either<Failure, List<ChatOrder>>> getOrders(String chatId) async => right(<ChatOrder>[
        chatOrderFromJson(<String, dynamic>{
          'id': 'o1',
          'order_number': 'ORD-1043',
          'status': 'dispatched',
          'total': '710.5',
          'currency_code': 'EGP'
        }),
      ]);

  Future<Either<Failure, Unit>> _send(String what, String key) async {
    sent.add(what);
    keys.add(key);
    return fails == null ? right(unit) : left(fails!);
  }

  @override
  Future<Either<Failure, Unit>> sendProducts(String id, List<String> products, {String? text, required String key}) =>
      _send('$products $text', key);
  @override
  Future<Either<Failure, Unit>> sendOrder(String id, String order, {required String key}) => _send(order, key);
  @override
  Stream<void> watch() => const Stream<void>.empty();
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Orders implements OrdersRepository {
  final List<(CreateOrderParams, String)> made = <(CreateOrderParams, String)>[];
  @override
  Future<Either<Failure, CommerceOrder>> createOrder(CreateOrderParams p, {required String clientKey}) async {
    made.add((p, clientKey));
    return right(CommerceOrder(
        id: 'new', orderNumber: 'ORD-9', status: OrderStatus.draft, total: p.total, createdAt: DateTime(2026)));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _ProductsRepo implements ProductRepository {
  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.memberName != #getProducts) throw UnimplementedError('${i.memberName}');
    final List<Product> all = <Product>[
      for (int n = 1; n <= 7; n++)
        Product.fromJson(<String, dynamic>{'id': 'p$n', 'name': 'Product $n', 'unit_price': n == 7 ? 0 : n * 10}),
    ];
    return Future<Either<Failure, ({List<Product> products, int total})>>.value(right((products: all, total: 7)));
  }
}

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Shop', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Workspace implements WorkspaceRepository {
  Set<String> modules = <String>{'crm', 'orders'};
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async =>
      right(WorkspaceAccess(role: WorkRole.sales, businessName: 'Shop', modules: modules, writable: modules));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Drafts implements ChatDraftRepository {
  final Map<String, String> kept = <String, String>{};
  @override
  Future<String?> read(String chatId) async => kept[chatId];
  @override
  Future<void> keep(String chatId, String? text) async => text == null ? kept.remove(chatId) : kept[chatId] = text;
}

void main() {
  final GetIt g = GetIt.instance;
  late _Inbox inbox;
  late _Orders orders;
  late _Workspace workspace;
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() async {
    await g.reset();
    inbox = _Inbox();
    orders = _Orders();
    workspace = _Workspace();
    g
      ..registerSingleton<InboxRepository>(inbox)
      ..registerSingleton<ChatDraftRepository>(_Drafts())
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(CreateOrder(orders))
      ..registerSingleton(GetCatalog(_ProductsRepo()))
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerInboxUseCases(g);
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(g.reset);

  GoRouter router() => GoRouter(initialLocation: '/chat', routes: <RouteBase>[
        GoRoute(path: '/chat', builder: (_, __) => const ChatPage(chatId: 'c')),
        GoRoute(
            path: '/orders/:id',
            builder: (_, GoRouterState s) => Scaffold(body: Text('page of order ${s.pathParameters['id']}'))),
      ]);

  Future<void> open(WidgetTester tester) async {
    phone(tester, const Size(402, 1500));
    await tester.pumpWidget(routedScreen(router()));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester, String what) async {
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    await tap(tester, find.text(what).last);
  }

  test('a card that is not whole falls back to its words', () {
    ChatCard? card(Map<String, dynamic> payload) =>
        messageFromJson(_row('x', 'in', 'order', payload, body: 'words'))!.card;
    expect(card(<String, dynamic>{'card': 'cart', 'lines': <dynamic>[]}), isNull);
    expect(card(<String, dynamic>{'card': 'products'}), isNull);
    expect(card(<String, dynamic>{'card': 'something new'}), isNull);
  });

  testWidgets('the cards and what a customer asks about', (WidgetTester tester) async {
    await open(tester);
    expect(find.text('Asked about this product'), findsOneWidget);
    expect(find.text('These are in stock'), findsOneWidget);
    expect(find.text('words for old apps'), findsNothing);
    expect(find.textContaining('690.5'), findsOneWidget);
    expect(find.textContaining('Today'), findsWidgets);
    expect(find.textContaining('ORD-1043'), findsOneWidget);
    expect(find.text('On the way'), findsOneWidget);
    expect(find.text('Open the invoice'), findsOneWidget);
  });

  testWidgets("a cart becomes a draft at today's price, and twice is the same order", (WidgetTester tester) async {
    await open(tester);
    await tap(tester, find.text('Make it an order'));
    expect(find.text('page of order new'), findsOneWidget);
    final (CreateOrderParams p, String key) = orders.made.single;
    expect(key, 'cart:cart');
    expect(p.confirmNow, isFalse);
    expect(p.channel, OrderChannel.whatsapp);
    expect(p.customerId, 'c1');
    expect(p.notes, 'Please wrap it');
    expect(p.lines.map((NewOrderLine l) => (l.productId, l.quantity, l.unitPrice)),
        <(String?, int, double)>[('p1', 2, 130), (null, 1, 450.5)]);
  });

  testWidgets('without orders nobody is offered one', (WidgetTester tester) async {
    workspace.modules = <String>{'crm'};
    await open(tester);
    expect(find.text('Make it an order'), findsNothing);
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Order'), findsNothing);
  });

  testWidgets('five products without a catalogue, and a dropped line sends them once', (WidgetTester tester) async {
    await open(tester);
    await add(tester, 'Products');
    for (int n = 1; n <= 6; n++) {
      await tap(tester, find.textContaining('Product $n'));
    }
    expect(find.text('Send 5 of 5'), findsOneWidget);
    expect(find.text('No price'), findsOneWidget);
    inbox.fails = const NetworkFailure();
    await tap(tester, find.text('Send 5 of 5'));
    expect(find.textContaining('the customer gets it once'), findsOneWidget);
    inbox.fails = null;
    await tap(tester, find.text('Send 5 of 5'));
    expect(find.text('Send 5 of 5'), findsNothing);
    expect(inbox.sent, <String>['[p1, p2, p3, p4, p5] null', '[p1, p2, p3, p4, p5] null']);
    expect(inbox.keys.toSet(), hasLength(1));
  });

  testWidgets('ten with a catalogue; Meta refusing is explained', (WidgetTester tester) async {
    inbox.catalogue = '123456';
    await open(tester);
    await add(tester, 'Products');
    await tap(tester, find.textContaining('Product 2'));
    expect(find.text('Send 1 of 10'), findsOneWidget);
    inbox.fails = const ServerFailure(userMessage: 'This needs App Review by Meta');
    await tap(tester, find.text('Send 1 of 10'));
    expect(find.textContaining('Your account is fine'), findsOneWidget);
    expect(find.textContaining('App Review'), findsNothing);
  });

  testWidgets('an order goes only after it is chosen and sent', (WidgetTester tester) async {
    inbox.rows = <Map<String, dynamic>>[_rows.first];
    await open(tester);
    await add(tester, 'Order');
    await tap(tester, find.textContaining('ORD-1043'));
    expect(inbox.sent, isEmpty);
    await tap(tester, find.text('Send'));
    expect(inbox.sent, <String>['o1']);
  });

  for (final (String name, String lang, bool dark, double text) in <(String, String, bool, double)>[
    ('shop_en_dark', 'en', true, 1),
    ('shop_ar_light', 'ar', false, 1),
    ('shop_ar_big', 'ar', false, 1.6),
  ]) {
    testWidgets(name, (WidgetTester tester) async {
      phone(tester, Size(402, text > 1 ? 2000 : 1500));
      setNumberLanguage(lang);
      await shootFrame(tester, name, routedScreen(router(), lang: lang, dark: dark, text: text));
      expect(tester.takeException(), isNull);
      await saveShot(tester, name);
      tester.view.physicalSize = const Size(402, 874) * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();
      await add(tester, lang == 'en' ? 'Products' : 'منتجات');
      await tap(tester, find.textContaining('Product 1'));
      await tap(tester, find.textContaining('Product 2'));
      expect(tester.takeException(), isNull);
      await saveShot(tester, '${name}_send');
    });
  }
}
