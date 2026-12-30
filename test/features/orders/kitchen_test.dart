import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/device/keep_awake.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:raqimo/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:raqimo/features/orders/domain/usecases/order_usecases.dart';
import 'package:raqimo/features/orders/presentation/cubit/kitchen_cubit.dart';
import 'package:raqimo/features/orders/presentation/pages/kitchen_page.dart';
import 'package:raqimo/features/orders/presentation/widgets/kitchen_ticket.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

class _Server extends Fake implements BackendApiClient {
  final List<_Json> orders = <_Json>[];
  final List<String> sent = <String>[];
  bool offline = false;

  void add(int n, {String status = 'confirmed', int ago = 5, String? notes, String channel = 'pos'}) => orders.add(
        <String, dynamic>{
          'id': 'o$n', 'order_number': 'ORD-2026-${'$n'.padLeft(5, '0')}', 'status': status, 'channel': channel, //
          'total': 100, 'notes': notes,
          'created_at': DateTime.now().toUtc().subtract(Duration(minutes: ago, seconds: 20)).toIso8601String(),
          'items': <_Json>[
            <String, dynamic>{'description': 'Koshary', 'quantity': 2, 'unit_price': 40, 'line_total': 80},
            <String, dynamic>{'description': 'Lentil soup', 'quantity': 1, 'unit_price': 20, 'line_total': 20},
          ],
        },
      );

  void _line() {
    if (offline) throw const BackendApiException(0, 'gone', isNetwork: true);
  }

  @override
  Future<List<dynamic>> getAll(String path, {Map<String, String?>? query, int max = 1000}) async {
    _line();
    final List<String> want = query!['status']!.split(',');
    return <_Json>[
      for (final _Json o in orders)
        if (want.contains(o['status'])) <String, dynamic>{...o},
    ];
  }

  @override
  Future<dynamic> post(String path, {Object? body}) async {
    final String id = path.split('/')[3];
    final String status = (body! as _Json)['status'] as String;
    sent.add('$id $status');
    _line();
    return orders.firstWhere((_Json o) => o['id'] == id)..['status'] = status;
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  bool write = true;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async => right(WorkspaceAccess(
      role: WorkRole.staff,
      businessName: 'Cairo Kitchen',
      modules: const <String>{'orders', 'kitchen'},
      writable: write ? const <String>{'orders'} : const <String>{}));
}

void main() {
  final GetIt g = GetIt.instance;
  late _Server server;
  late _Access access;
  final List<Object?> awake = <Object?>[];

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() async {
    await g.reset();
    server = _Server();
    access = _Access();
    awake.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(KeepAwake.channel,
        (MethodCall c) async {
      awake.add(c.arguments);
      return null;
    });
    final OrdersRepositoryImpl repo = OrdersRepositoryImpl(OrdersRemoteDataSource(server));
    g.registerFactory(() => KitchenCubit(GetOrders(repo), ChangeOrderStatus(repo), access));
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(g.reset);

  Widget app({String lang = 'en', bool dark = false, double text = 1}) {
    setNumberLanguage(lang);
    return screen(const KitchenPage(), lang: lang, dark: dark, text: text);
  }

  Future<void> open(WidgetTester tester, [Size size = const Size(1180, 820)]) async {
    phone(tester, size);
    await tester.pumpWidget(app());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// The page looks for orders for ever, so it is taken down at the end.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a new order appears by itself, and the screen stays on', (WidgetTester tester) async {
    server.add(1, ago: 31);
    await open(tester);
    expect(find.textContaining('#1'), findsOneWidget);
    expect(find.text('31 min'), findsOneWidget);
    server.add(2);
    await tester.pump(KitchenPage.lookEvery);
    await tester.pump();
    expect(find.textContaining('#2'), findsOneWidget);
    expect(awake, <Object?>[true]);
    await leave(tester);
    expect(awake, <Object?>[true, false]);
  });

  testWidgets('a wrong tap is taken back before the server hears of it', (WidgetTester tester) async {
    server.add(1);
    await open(tester);
    await tester.tap(find.text('Start cooking'));
    await tester.pump();
    await tester.tap(find.text('Undo'));
    await tester.pump(KitchenCubit.undoFor * 2);
    expect(server.sent, isEmpty);
    expect(find.text('New · 1'), findsOneWidget);

    // Without undo it goes on after a moment, once.
    await tester.tap(find.text('Start cooking'));
    await tester.pump(KitchenCubit.undoFor);
    await tester.pump(const Duration(seconds: 1));
    expect(server.sent, <String>['o1 fulfilling']);
    expect(find.text('Cooking · 1'), findsOneWidget);
    expect(find.text('It is ready'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('leaving sends what still waits', (WidgetTester tester) async {
    server.add(1, status: 'ready');
    await open(tester);
    await tester.tap(find.text('Handed over'));
    await tester.pump();
    await leave(tester);
    expect(server.sent, <String>['o1 delivered']);
  });

  testWidgets('without a connection it says that orders may be missing', (WidgetTester tester) async {
    server.add(1);
    await open(tester);
    server.offline = true;
    await tester.tap(find.text('Start cooking'));
    await tester.pump(KitchenCubit.undoFor);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('New orders may be missing'), findsOneWidget);
    expect(find.text('Start cooking'), findsOneWidget, reason: 'the order did not move');
    server.offline = false;
    await tester.pump(KitchenPage.lookEvery);
    await tester.pump();
    expect(find.textContaining('New orders may be missing'), findsNothing);
    await leave(tester);
  });

  testWidgets('somebody else moved it first', (WidgetTester tester) async {
    server.add(1);
    await open(tester);
    await tester.pump(const Duration(seconds: 12));
    await tester.tap(find.text('Start cooking'));
    server.orders.single['status'] = 'cancelled';
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(KitchenCubit.undoFor);
    expect(server.sent, isEmpty);
    expect(find.text('No orders to cook'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('who may only look gets no buttons', (WidgetTester tester) async {
    access.write = false;
    server.add(1);
    await open(tester);
    expect(find.byType(KitchenTicket), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    await leave(tester);
  });

  for (final (String lang, bool dark, Size size, double text) in <(String, bool, Size, double)>[
    ('en', true, const Size(1180, 820), 1),
    ('ar', false, const Size(1180, 820), 1),
    ('en', true, const Size(390, 844), 1),
    ('ar', false, const Size(390, 844), 1),
    ('ar', true, const Size(320, 700), 1.6),
    ('en', false, const Size(844, 390), 1),
  ]) {
    testWidgets('twenty open orders $lang ${size.width} $text', (WidgetTester tester) async {
      phone(tester, size);
      for (int i = 1; i <= 20; i++) {
        server.add(i,
            status: i < 6 ? 'ready' : (i < 13 ? 'fulfilling' : 'confirmed'),
            ago: 44 - i * 2,
            channel: i.isEven ? 'whatsapp' : 'pos',
            notes: i % 6 == 1 ? (lang == 'ar' ? 'بدون بصل من فضلك' : 'No onions please') : null);
      }
      final String name = 'kitchen_${lang}_${size.width.round()}_$text';
      await shootFrame(tester, name, app(lang: lang, dark: dark, text: text), const Duration(seconds: 1));
      await tester.tap(find.byType(FilledButton).first);
      await tester.pump(const Duration(milliseconds: 400));
      await saveShot(tester, '${name}_tap');
      expect(tester.takeException(), isNull);
      await leave(tester);
    });
  }
}
