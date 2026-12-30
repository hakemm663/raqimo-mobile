import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/state/load_cubit.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/live/data/live_remote_data_source.dart';
import 'package:raqimo/features/live/data/live_repository_impl.dart';
import 'package:raqimo/features/live/domain/entities/live_view.dart';
import 'package:raqimo/features/live/domain/usecases/get_live_view.dart';
import 'package:raqimo/features/live/presentation/cubit/live_cubit.dart';
import 'package:raqimo/features/live/presentation/pages/live_page.dart';
import 'package:raqimo/features/live/presentation/widgets/live_strip.dart';
import 'package:raqimo/features/live/presentation/widgets/live_text.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations_en.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

_Json _place(String key, int count, int needs) => <String, dynamic>{'key': key, 'count': count, 'needsYou': needs};
_Json _move(String id, String to, String kind, String en, String ar, {num? amount}) => <String, dynamic>{
      'id': id, 'at': '2026-12-20T09:30:00Z', 'from': null, 'to': to, 'kind': kind, //
      'title': <String, dynamic>{'en': en, 'ar': ar}, 'amount': amount,
    };

final _Json _furniture = <String, dynamic>{
  'type': 'furniture', 'currency': 'EGP', 'at': '2026-12-20T10:00:00Z', 'empty': false, //
  'places': <dynamic>[
    _place('chat', 2, 2), _place('approval', 0, 0), _place('quote', 5, 1), _place('workshop', 7, 0), //
    _place('delivery', 3, 0), _place('money', 9, 4), _place('drone', 1, 1),
  ],
  'moves': <dynamic>[
    _move('paid:p1', 'money', 'payment', 'Payment received', 'تم استلام دفعة', amount: 4500),
    _move('order:o1:in', 'workshop', 'order', 'New order 1042', 'طلب جديد 1042', amount: 12000),
  ],
};

class _Server extends Fake implements BackendApiClient {
  _Server(this.json);
  _Json json;
  bool offline = false;
  int calls = 0;
  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    calls++;
    if (offline) throw const BackendApiException(0, 'No connection', isNetwork: true);
    expect(path, '/workflows/live');
    return json;
  }
}

class _Access extends Fake implements GetWorkspaceAccess {
  _Access([this.role = WorkRole.owner]);
  final WorkRole role;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async => right(WorkspaceAccess(
        role: role,
        businessName: 'Shop',
        businessType: 'furniture',
        // The server adds this module for everybody.
        modules: const <String>{'workflows'},
        writable: const <String>{},
      ));
}

class _Workspace extends Cubit<OsState<WorkspaceSnapshot>> implements WorkspaceCubit {
  _Workspace(super.initialState);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

void main() {
  late _Server server;
  late _Server phoneCopy;

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() {
    server = _Server(_furniture);
    phoneCopy = _Server(_furniture);
  });
  tearDown(() => setNumberLanguage('en'));

  GetLiveView from(BackendApiClient c) => GetLiveView(LiveRepositoryImpl(LiveRemoteDataSource(c)));
  LiveCubit cubit() => LiveCubit(_Access(), from(server), saved: from(phoneCopy));

  Widget page(LiveCubit c, {String lang = 'en', bool dark = false, double text = 1}) {
    setNumberLanguage(lang);
    return screen(BlocProvider<LiveCubit>.value(value: c, child: const LivePageView()),
        lang: lang, dark: dark, text: text);
  }

  test('the places of the server, what needs a person first, then the busiest', () {
    final LiveView v = liveViewFromJson(_furniture);
    expect(v.places.length, 6, reason: 'an unknown place is left out');
    expect(v.busiestFirst.map((LivePlace p) => p.place),
        <Place>[Place.money, Place.chat, Place.quote, Place.workshop, Place.delivery, Place.approval]);
    expect(v.needsYou, 7);
  });

  test('a new account gets an example of its own places, marked as one', () {
    final LiveView v = liveViewFromJson(<String, dynamic>{
      ..._furniture,
      'empty': true,
      'places': <dynamic>[_place('chat', 0, 0), _place('kitchen', 0, 0)],
      'moves': <dynamic>[],
    });
    expect(v.example, isTrue);
    expect(v.places.map((LivePlace p) => p.place), <Place>[Place.chat, Place.kitchen]);
  });

  test('a movement opens the thing itself', () {
    final AppLocalizationsEn l = AppLocalizationsEn();
    final LiveView v = liveViewFromJson(_furniture);
    expect(movePath(l, v.moves.last), '/orders/o1');
    expect(movePath(l, v.moves.first), '/invoices');
  });

  test('only what came after the first answer is new', () async {
    final LiveCubit c = cubit();
    await c.load();
    expect((c.state as LoadDone<LiveData>).data.fresh, isEmpty);
    server.json = <String, dynamic>{
      ..._furniture,
      'moves': <dynamic>[
        _move('chat:c1:x', 'chat', 'message', 'Message from Mona', 'رسالة من منى'),
        ..._furniture['moves'] as List<dynamic>,
      ],
    };
    await c.load(quiet: true);
    expect((c.state as LoadDone<LiveData>).data.fresh, <String>{'chat:c1:x'});
    await c.load(quiet: true);
    expect((c.state as LoadDone<LiveData>).data.fresh, isEmpty);
    await c.close();
  });

  testWidgets('a new thing gives one light tap, and none with reduced motion', (WidgetTester tester) async {
    final List<Object?> taps = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall c) async {
      if (c.method == 'HapticFeedback.vibrate') taps.add(c.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    phone(tester);
    for (final bool still in <bool>[false, true]) {
      server.json = _furniture;
      final LiveCubit c = cubit();
      await c.load();
      // The test screen switches motion off, so it is set again inside it.
      await tester.pumpWidget(screen(Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: BlocProvider<LiveCubit>.value(key: ObjectKey(c), value: c, child: const LivePageView()),
        ),
      )));
      await tester.pump(const Duration(seconds: 1));
      expect(taps.length, still ? 1 : 0);
      server.json = <String, dynamic>{
        ..._furniture,
        'moves': <dynamic>[_move('order:o2:in', 'workshop', 'order', 'New order 1043', 'طلب جديد 1043')],
      };
      await c.load(quiet: true);
      await tester.pump(const Duration(seconds: 1));
      expect(taps.length, 1);
      expect(find.text('New'), findsOneWidget);
      await c.close();
    }
  });

  testWidgets('without a connection it shows the last copy and says when it was', (WidgetTester tester) async {
    phone(tester);
    server.offline = true;
    final LiveCubit c = cubit();
    await c.load();
    await tester.pumpWidget(page(c));
    await tester.pumpAndSettle();
    expect(find.textContaining('No connection. This is how it was at'), findsOneWidget);

    phoneCopy.offline = true;
    final LiveCubit none = cubit();
    await none.load();
    await tester.pumpWidget(page(none));
    await tester.pumpAndSettle();
    expect(find.text('We could not load the live view'), findsOneWidget);
  });

  testWidgets('it reads again when the app comes back to the front', (WidgetTester tester) async {
    phone(tester);
    final LiveCubit c = cubit();
    await c.load();
    await tester.pumpWidget(page(c));
    await tester.pumpAndSettle();
    final int before = server.calls;
    for (final AppLifecycleState s in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(server.calls, before + 1);
  });

  test('only the owner and admins see it', () async {
    for (final WorkRole r in WorkRole.values) {
      final WorkspaceAccess a = (await _Access(r)(const NoParams())).toNullable()!;
      expect(a.managesWorkflows, r == WorkRole.owner || r == WorkRole.admin, reason: r.name);
    }
  });

  for (final (String lang, bool dark, double text, double width) in <(String, bool, double, double)>[
    ('en', true, 1, 390),
    ('ar', false, 1, 390),
    ('ar', true, 1.6, 320),
  ]) {
    testWidgets('fits, $lang $text', (WidgetTester tester) async {
      phone(tester, Size(width, 844));
      final LiveCubit c = cubit();
      await c.load();
      await shootFrame(tester, 'live_${lang}_$text', page(c, lang: lang, dark: dark, text: text));
      server.json = <String, dynamic>{..._furniture, 'empty': true};
      await c.load();
      await tester.pumpAndSettle();
      expect(find.text(lang == 'ar' ? 'مثال' : 'Example'), findsOneWidget);
      await saveShot(tester, 'live_example_${lang}_$text');
      server.json = _furniture;
      await c.load();
      setNumberLanguage(lang);
      await shootFrame(
        tester,
        'live_strip_${lang}_$text',
        screen(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<WorkspaceCubit>(create: (_) => _Workspace(const OsLoading<WorkspaceSnapshot>())),
              BlocProvider<LiveCubit>.value(value: c),
            ],
            child: const Scaffold(body: Center(child: LiveStripView())),
          ),
          lang: lang,
          dark: dark,
          text: text,
        ),
      );
      expect(find.textContaining(lang == 'ar' ? 'الفلوس' : 'Money'), findsOneWidget);
    });
  }
}
