import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/crm/domain/entities/crm.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/proposals/data/models/proposal_model.dart';
import 'package:raqimo/features/proposals/domain/entities/proposal.dart';
import 'package:raqimo/features/proposals/domain/repositories/proposal_repository.dart';
import 'package:raqimo/features/proposals/proposals_di.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();
final DateTime _now = DateTime.now();

GoRouter _router(String at) => GoRouter(
        initialLocation: at,
        initialExtra: at == '/proposals/new'
            ? const Deal(
                id: 'd1',
                title: 'Website',
                value: 20000,
                currency: 'EGP',
                stage: DealStage.proposal,
                probability: 60,
                customerId: 'c1',
                customerName: 'Mona Adel')
            : null,
        routes: <RouteBase>[
          ...sellRoutes,
          GoRoute(
              path: '/invoice/:id',
              builder: (_, GoRouterState s) => Scaffold(body: Text('invoice ${s.pathParameters['id']}'))),
        ]);

/// As the server answers: the row is snake_case, its lines camelCase.
Map<String, dynamic> _row(String id, String status,
        {num total = 11500, String title = 'Website redesign', String? until}) =>
    <String, dynamic>{
      'id': id,
      'proposal_number': 'PROP-$id',
      'title': title,
      'status': status,
      'currency': 'EGP',
      'line_items': <dynamic>[
        <String, dynamic>{
          'description': 'Design',
          'descriptionAr': 'تصميم',
          'quantity': 1,
          'unitPrice': 8000,
          'lineTotal': 8000,
          'productId': 'p1'
        },
        <String, dynamic>{
          'description': 'Pages',
          'quantity': 2.5,
          'unitPrice': 1600,
          'lineTotal': 4000,
          'productId': null
        },
      ],
      'subtotal': '12000.00',
      'discount': 500,
      'total': total,
      'valid_until': until,
      'notes': 'Half before we start.',
      'sent_at': status == 'draft' ? null : '2026-12-20T09:00:00+00:00',
      'responded_at': null,
      'converted_invoice_id': status == 'converted' ? 'inv' : null,
      'created_at': '2026-12-19T09:00:00+00:00',
      'customer': <String, dynamic>{
        'id': 'c1',
        'code': 'C-1',
        'name': 'Mona Adel',
        'name_ar': null,
        'phone': null,
        'email': null
      },
      'deal': <String, dynamic>{'id': 'd1', 'title': 'Website', 'stage': 'proposal'},
    };

String _day(int add) => DateTime.utc(_now.year, _now.month, _now.day + add).toIso8601String().substring(0, 10);

class _Proposals implements ProposalRepository {
  List<Proposal> all = <Proposal>[
    proposalFromJson(_row('1', 'sent', until: _day(2))),
    proposalFromJson(_row('2', 'accepted', total: 6000, title: 'Yearly support')),
    proposalFromJson(_row('3', 'draft', title: 'Shop signs')),
    proposalFromJson(_row('4', 'converted', title: 'Logo')),
  ];
  final List<String> calls = <String>[];
  ProposalDraft? saved;
  Failure? fails;

  @override
  Future<Either<Failure, List<Proposal>>> getAll() async => fails == null ? right(all) : left(fails!);
  @override
  Future<Either<Failure, Proposal>> getOne(String id) async => right(all.firstWhere((Proposal p) => p.id == id));
  @override
  Future<Either<Failure, Proposal>> save(ProposalDraft d, {String? id}) async {
    saved = d;
    calls.add('save ${id ?? 'new'}');
    return right(all[2]);
  }

  @override
  Future<Either<Failure, Proposal>> move(String id, ProposalMove m) async {
    if (fails case final Failure f) return left(f);
    calls.add('${m.name} $id');
    final Proposal next = proposalFromJson(_row(
        id,
        switch (m) {
          ProposalMove.send => 'sent',
          ProposalMove.accept => 'accepted',
          ProposalMove.reject => 'rejected',
        }));
    all = <Proposal>[for (final Proposal p in all) p.id == id ? next : p];
    return right(next);
  }

  @override
  Future<Either<Failure, String>> toInvoice(String id) async {
    calls.add('invoice $id');
    return right('inv');
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    calls.add('delete $id');
    return right(unit);
  }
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
  Set<String> write = <String>{'proposals', 'invoices'};
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role, businessName: 'Sample', modules: const <String>{'crm', 'proposals'}, writable: write));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

Future<void> _pump(WidgetTester tester, String at,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router(at),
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
  late _Proposals repo;
  late _Workspace workspace;
  setUpAll(_loadFonts);
  setUp(() {
    repo = _Proposals();
    workspace = _Workspace();
    GetIt.I
      ..registerSingleton<ProposalRepository>(repo)
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerProposalUseCases(GetIt.I);
  });
  tearDown(GetIt.I.reset);

  test('reads the row the server sends', () {
    final Proposal p = proposalFromJson(_row('1', 'sent', until: '2026-12-31'));
    expect((p.subtotal, p.discount, p.total), (12000, 500, 11500));
    expect(p.lines.last.total, 4000);
    expect(p.lines.first.descriptionAr, 'تصميم');
    expect(p.validUntil, DateTime(2026, 12, 31));
    expect((p.customerName, p.dealTitle), ('Mona Adel', 'Website'));
    expect(ProposalStatus.of('something new'), ProposalStatus.draft);
  });

  test('a new proposal leaves empty fields out, an edit clears them', () {
    const ProposalDraft d = ProposalDraft(
        title: ' Site ',
        currency: 'EGP',
        lines: <ProposalLine>[ProposalLine(description: 'Work', quantity: 1, unitPrice: 5)]);
    expect(proposalToJson(d, isNew: true), <String, dynamic>{
      'title': 'Site',
      'currency': 'EGP',
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'description': 'Work', 'quantity': 1.0, 'unitPrice': 5.0}
      ],
    });
    final Map<String, dynamic> edit = proposalToJson(d, isNew: false);
    expect(edit.containsKey('customerId') && edit['customerId'] == null, isTrue);
    expect(edit.containsKey('validUntil') && edit['validUntil'] == null, isTrue);
    expect(edit.containsKey('currency'), isFalse);
  });

  test('a discount above the work is not ready', () {
    const List<ProposalLine> lines = <ProposalLine>[ProposalLine(description: 'Work', quantity: 2, unitPrice: 50)];
    expect(const ProposalDraft(title: 'a', lines: lines, discount: 100).isReady, isTrue);
    expect(const ProposalDraft(title: 'a', lines: lines, discount: 101).isReady, isFalse);
    expect(const ProposalDraft(title: 'a', lines: <ProposalLine>[]).isReady, isFalse);
  });

  testWidgets('list shows what waits, filters, and opens one', (WidgetTester tester) async {
    await _pump(tester, '/proposals');
    expect(find.textContaining('11,500'), findsWidgets);
    await _save(tester, 'prop_list_dark');
    await tester.ensureVisible(find.text('Accepted · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accepted · 1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yearly support'), findsOneWidget);
    expect(find.textContaining('Shop signs'), findsNothing);
    await tester.tap(find.textContaining('Yearly support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create invoice'));
    await tester.pumpAndSettle();
    expect(repo.calls, <String>['invoice 2']);
    expect(find.text('invoice inv'), findsOneWidget);
  });

  testWidgets('sent: the answer is written down', (WidgetTester tester) async {
    await _pump(tester, '/proposals/1', mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'prop_page_light_ar');
    await tester.tap(find.text('العميل وافق'));
    await tester.pumpAndSettle();
    expect(repo.calls, <String>['accept 1']);
    expect(find.text('إنشاء فاتورة'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a salesperson sees who can invoice, not a button that fails', (WidgetTester tester) async {
    workspace
      ..role = WorkRole.sales
      ..write = <String>{'proposals'};
    await _pump(tester, '/proposals/2');
    expect(find.text('Create invoice'), findsNothing);
    expect(find.textContaining('owner or accountant'), findsOneWidget);
  });

  testWidgets('draft: marked sent, or deleted by a manager only', (WidgetTester tester) async {
    await _pump(tester, '/proposals/3');
    await _save(tester, 'prop_page_dark');
    await tester.scrollUntilVisible(find.text('Delete proposal'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Mark as sent'));
    await tester.pumpAndSettle();
    expect(repo.calls, <String>['send 3']);
    expect(find.text('Delete proposal'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a viewer reads only', (WidgetTester tester) async {
    workspace.write = <String>{};
    await _pump(tester, '/proposals/3');
    expect(find.text('Mark as sent'), findsNothing);
    await _pump(tester, '/proposals');
    expect(find.byTooltip('New proposal'), findsNothing);
  });

  testWidgets('form from a deal: own line, total, save', (WidgetTester tester) async {
    await _pump(tester, '/proposals/new');
    expect(find.textContaining('Mona Adel'), findsOneWidget);
    await tester.tap(find.text('Write a line'));
    await tester.pumpAndSettle();
    // The sheet's three fields come after the page's own.
    final int first = find.byType(TextField).evaluate().length - 3;
    await tester.enterText(find.byType(TextField).at(first), 'Shop design');
    await tester.enterText(find.byType(TextField).at(first + 1), '2');
    await tester.enterText(find.byType(TextField).at(first + 2), '12500');
    await tester.pumpAndSettle();
    await _save(tester, 'prop_line_dark');
    await tester.tap(find.textContaining('Save ·'));
    await tester.pumpAndSettle();
    await _save(tester, 'prop_form_dark');
    await tester.tap(find.textContaining('Save draft'));
    await tester.pumpAndSettle();
    expect(repo.saved!.total, 25000);
    expect((repo.saved!.customerId, repo.saved!.dealId), ('c1', 'd1'));
    expect(repo.calls, <String>['save new']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('large text and Arabic fit; failure offers a retry', (WidgetTester tester) async {
    for (final String at in <String>['/proposals', '/proposals/1', '/proposals/new']) {
      await _pump(tester, at, lang: 'ar', text: 1.5);
      expect(tester.takeException(), isNull, reason: at);
    }
    repo.fails = const NetworkFailure();
    await _pump(tester, '/proposals');
    expect(find.text('Retry'), findsOneWidget);
  });
}
