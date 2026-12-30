import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/state/load_cubit.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/core/utils/bi_text.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/workflows/data/workflow_remote_data_source.dart';
import 'package:raqimo/features/workflows/data/workflow_repository_impl.dart';
import 'package:raqimo/features/workflows/domain/entities/flow_run.dart';
import 'package:raqimo/features/workflows/domain/entities/workflow.dart';
import 'package:raqimo/features/workflows/domain/usecases/workflow_usecases.dart';
import 'package:raqimo/features/workflows/presentation/cubit/workflow_cubits.dart';
import 'package:raqimo/features/workflows/presentation/pages/flow_run_page.dart';
import 'package:raqimo/features/workflows/presentation/pages/workflows_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

typedef _Json = Map<String, dynamic>;

_Json _bi(String en, String ar) => <String, dynamic>{'en': en, 'ar': ar};
_Json _planned(String kind, String en, String ar) => <String, dynamic>{'key': en, 'kind': kind, 'label': _bi(en, ar)};

/// The server: keeps what is saved, as production does.
class _Server extends Fake implements BackendApiClient {
  String saleMode = 'ask';
  _Json saleConfig = <String, dynamic>{};
  bool stopped = false;
  bool refuse = false;
  final List<(String, Object?)> puts = <(String, Object?)>[];
  final List<_Json> asked = <_Json>[];

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    if (path == '/workflows') {
      return <String, dynamic>{
        'stopped': stopped,
        'workflows': <dynamic>[
          <String, dynamic>{
            'key': 'sale', 'label': _bi('From chat to sale', 'من المحادثة إلى البيع'), 'runs': 'engine', //
            'mode': saleMode, 'config': saleConfig,
            'steps': <dynamic>[
              _planned('check', 'Prices from your catalogue', 'الأسعار من كتالوجك'),
              _planned('check', 'Can we do it?', 'هل نقدر ننفذه؟'),
              _planned('approval', 'Approval', 'الموافقة'),
              _planned('action', 'Order or quotation created', 'إنشاء الطلب أو عرض السعر'),
              _planned('message', 'Customer told', 'إبلاغ العميل'),
            ],
            'last30Days': <String, dynamic>{'started': 14, 'waiting': 1, 'failed': 2},
          },
          <String, dynamic>{
            'key': 'cost', 'label': _bi('Cost guard', 'حارس التكاليف'), 'runs': 'engine', 'mode': 'ask', //
            'config': <String, dynamic>{}, 'steps': <dynamic>[],
            'last30Days': <String, dynamic>{'started': 0, 'waiting': 0, 'failed': 0},
          },
          <String, dynamic>{
            'key': 'till', 'label': _bi('Till', 'الكاشير'), 'runs': 'built_in', 'mode': null, //
            'config': <String, dynamic>{}, 'steps': <dynamic>[],
            'last30Days': <String, dynamic>{'started': 0, 'waiting': 0, 'failed': 0},
          },
        ],
      };
    }
    if (path == '/workflows/runs') {
      asked.add(query!);
      final int offset = int.parse(query['offset']!);
      return <String, dynamic>{
        'data': <dynamic>[
          if (query['status'] == 'failed')
            _run('f1', 'failed', 'error')
          else if (offset == 0) ...<dynamic>[_run('r1', 'waiting', null), _run('r2', 'done', 'order_created')]
          // The list moved while it was read: r2 comes again.
          else ...<dynamic>[_run('r2', 'done', 'order_created'), _run('r3', 'stopped', 'replaced')],
        ],
        'pagination': <String, dynamic>{'total': query['status'] == 'failed' ? 1 : 3},
      };
    }
    return <String, dynamic>{
      ..._run('r1', 'waiting', null),
      'conversation_id': 'c1',
      'steps': <dynamic>[
        _step(2, 'approval', 'waiting', 'Approval', 'الموافقة'),
        _step(1, 'check', 'done', 'Prices from your catalogue', 'الأسعار من كتالوجك',
            en: '2 × Blue mug = 300 EGP', ar: '2 × كوب أزرق = 300 ج.م'),
      ],
    };
  }

  @override
  Future<dynamic> put(String path, {Object? body}) async {
    if (refuse) throw const BackendApiException(403, 'Not allowed.');
    puts.add((path, body));
    final _Json b = body! as _Json;
    if (path == '/workflows/all') {
      stopped = b['mode'] == 'off';
    } else {
      saleMode = b['mode'] as String;
      saleConfig = <String, dynamic>{...saleConfig, ...b}..remove('mode');
    }
    return <String, dynamic>{};
  }

  static _Json _run(String id, String status, String? outcome) => <String, dynamic>{
        'id': id, 'workflow': 'sale', 'status': status, 'title_en': 'Mona: Blue mug', 'title_ar': 'منى: كوب أزرق', //
        'outcome': outcome, 'subject_type': outcome == 'order_created' ? 'orders' : null, 'subject_id': 'o1',
        'updated_at': '2026-12-20T09:30:00Z', 'created_at': '2026-12-20T09:00:00Z',
      };

  static _Json _step(int seq, String kind, String status, String le, String la, {String? en, String? ar}) =>
      <String, dynamic>{
        'id': 's$seq', 'seq': seq, 'kind': kind, 'status': status, 'label_en': le, 'label_ar': la, //
        'detail_en': en, 'detail_ar': ar, 'decision': null, 'note': null, 'created_at': '2026-12-20T09:0$seq:00Z',
      };
}

class _Access extends Fake implements GetWorkspaceAccess {
  _Access(this.type);
  final String type;
  @override
  Future<Either<Failure, WorkspaceAccess>> call(NoParams params) async => right(WorkspaceAccess(
        role: WorkRole.owner,
        businessName: 'Shop',
        businessType: type,
        modules: const <String>{'workflows'},
        writable: const <String>{},
      ));
}

void main() {
  late _Server server;
  late WorkflowRepositoryImpl repo;

  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() {
    server = _Server();
    repo = WorkflowRepositoryImpl(WorkflowRemoteDataSource(server));
  });
  tearDown(() => setNumberLanguage('en'));

  Widget page({String lang = 'en', bool dark = false, double text = 1, String type = 'retail'}) {
    setNumberLanguage(lang);
    return screen(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<WorkflowsCubit>(
              create: (_) =>
                  WorkflowsCubit(_Access(type), GetWorkflows(repo), ChangeWorkflow(repo), StopWorkflows(repo))..load()),
          BlocProvider<FlowRunsCubit>(create: (_) => FlowRunsCubit(_Access(type), GetFlowRuns(repo))..load()),
        ],
        child: const WorkflowsView(currency: 'EGP'),
      ),
      lang: lang,
      dark: dark,
      text: text,
    );
  }

  Widget runPage({String lang = 'en', bool dark = false}) {
    setNumberLanguage(lang);
    return screen(
      BlocProvider<FlowRunCubit>(
        create: (_) => FlowRunCubit(_Access('retail'), GetFlowRun(repo), 'r1')..load(),
        child: const FlowRunView(),
      ),
      lang: lang,
      dark: dark,
    );
  }

  testWidgets('a limit is set, sent, and still there when the page opens again', (WidgetTester tester) async {
    phone(tester, const Size(390, 1400));
    await shootFrame(tester, 'flows_en_light', page());
    expect(find.text('Asks you'), findsNWidgets(2));

    await tester.tap(find.text('From chat to sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('By itself'));
    await tester.pump();
    expect(find.textContaining('Without one, Raqimo still asks'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '2500');
    await tester.pump();
    await saveShot(tester, 'flow_form_en');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(server.puts.single.$1, '/workflows/sale');
    expect(server.puts.single.$2, <String, dynamic>{'mode': 'auto', 'autoUpTo': 2500.0});
    expect(find.textContaining('up to EGP 2,500'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('From chat to sale'));
    await tester.pumpAndSettle();
    expect(find.text('2500'), findsOneWidget);
    // Asking again takes the limit away.
    await tester.tap(find.text('Ask me'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(server.puts.last.$2, <String, dynamic>{'mode': 'ask', 'autoUpTo': 0.0});
  });

  testWidgets('a refused change keeps the form open and says why', (WidgetTester tester) async {
    phone(tester, const Size(390, 1400));
    server.refuse = true;
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('From chat to sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect(server.saleMode, 'ask');
  });

  testWidgets('stopping everything asks once', (WidgetTester tester) async {
    phone(tester, const Size(390, 1800));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop everything'));
    await tester.pumpAndSettle();
    expect(server.puts, isEmpty);
    await tester.tap(find.text('Keep running'));
    await tester.pumpAndSettle();
    expect(server.puts, isEmpty);

    await tester.tap(find.text('Stop everything'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop everything').last);
    await tester.pumpAndSettle();
    expect(server.puts.single.$1, '/workflows/all');
    expect(server.puts.single.$2, <String, dynamic>{'mode': 'off'});
    expect(find.text('Everything is stopped'), findsOneWidget);

    await tester.tap(find.text('Start again'));
    await tester.pumpAndSettle();
    expect(server.puts.last.$2, <String, dynamic>{'mode': 'auto'});
    expect(find.text('Everything is stopped'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('what needs the owner is one tap away', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 runs could not finish'));
    await tester.pumpAndSettle();
    expect(server.asked.last['status'], 'failed');
    expect(find.textContaining('Mona: Blue mug'), findsOneWidget);
    expect(find.textContaining('Needs you'), findsNWidgets(2));
  });

  testWidgets('automations with their own page have no switch', (WidgetTester tester) async {
    phone(tester, const Size(390, 1800));
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('Set from their own page'), findsOneWidget);
    expect(find.text('Till'), findsOneWidget);
    expect(find.byIcon(Icons.point_of_sale_outlined), findsOneWidget);
  });

  test('more activity is added without doubles', () async {
    final FlowRunsCubit cubit = FlowRunsCubit(_Access('retail'), GetFlowRuns(repo));
    await cubit.load();
    expect(await cubit.more(), isNull);
    final RunsData s = (cubit.state as LoadDone<RunsData>).data;
    expect(s.runs.map((FlowRun r) => r.id), <String>['r1', 'r2', 'r3']);
    expect(server.asked.last['offset'], '2');
    await cubit.close();
  });

  test('who may never run alone', () {
    Workflow w(String key) => Workflow(key: key, label: const BiText('', ''), builtIn: false);
    expect(w('cost').modesFor('retail'), isNot(contains(FlowMode.auto)));
    expect(w('sale').modesFor('pharmacy'), isNot(contains(FlowMode.auto)));
    expect(w('sale').modesFor('retail'), contains(FlowMode.auto));
    expect(w('brief').modesFor('retail'), <FlowMode>[FlowMode.auto, FlowMode.off]);
  });

  testWidgets('a run shows its steps in order and leads to the answer', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(runPage());
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Prices from your catalogue')).dy,
      lessThan(tester.getTopLeft(find.text('Approval')).dy),
    );
    expect(find.text('Answer now'), findsOneWidget);
    expect(find.text('Open the chat'), findsOneWidget);
  });

  for (final (String lang, bool dark, double text) in <(String, bool, double)>[
    ('en', true, 1),
    ('ar', false, 1),
    ('ar', true, 1.6),
  ]) {
    testWidgets('fits, $lang $text', (WidgetTester tester) async {
      phone(tester);
      await shootFrame(tester, 'flows_${lang}_$text', page(lang: lang, dark: dark, text: text));
      await tester.tap(find.text(lang == 'ar' ? 'السجل' : 'Activity'));
      await tester.pumpAndSettle();
      await saveShot(tester, 'flow_log_${lang}_$text');
      await shootFrame(tester, 'flow_run_${lang}_$text', runPage(lang: lang, dark: dark));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no connection: says so and offers another try', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(screen(BlocProvider<FlowRunCubit>(
      create: (_) => FlowRunCubit(_Access('retail'), GetFlowRun(_Offline()), 'r1')..load(),
      child: const FlowRunView(),
    )));
    await tester.pumpAndSettle();
    expect(find.text('We could not load this run'), findsOneWidget);
  });
}

class _Offline extends Fake implements WorkflowRepositoryImpl {
  @override
  Future<Either<Failure, FlowRun>> run(String id) async => left(const NetworkFailure());
}
