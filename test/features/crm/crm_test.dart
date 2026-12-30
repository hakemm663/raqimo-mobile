import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/crm/crm_di.dart';
import 'package:raqimo/features/crm/data/models/crm_models.dart';
import 'package:raqimo/features/crm/data/repositories/consent_repository_impl.dart';
import 'package:raqimo/features/crm/domain/entities/consent.dart';
import 'package:raqimo/features/crm/domain/entities/crm.dart';
import 'package:raqimo/features/crm/domain/repositories/consent_repository.dart';
import 'package:raqimo/features/crm/domain/entities/sales_overview.dart';
import 'package:raqimo/features/crm/domain/repositories/crm_repository.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();
final DateTime _now = DateTime.now();
DateTime _in(int days, [int hour = 12]) => DateTime(_now.year, _now.month, _now.day + days, hour);

GoRouter _router(String at) => GoRouter(initialLocation: at, routes: <RouteBase>[
      ...sellRoutes,
      GoRoute(
          path: '/invoice/:id',
          builder: (_, GoRouterState s) => Scaffold(body: Text('invoice ${s.pathParameters['id']}'))),
    ]);

Deal _d(String id, String title, double value, DealStage stage,
        {DateTime? close, String currency = 'EGP', String? invoice, DateTime? won}) =>
    Deal(
      id: id,
      title: title,
      value: value,
      currency: currency,
      stage: stage,
      probability: stage.chance,
      expectedClose: close,
      invoiceId: invoice,
      wonAt: won,
      customerId: 'c1',
      customerName: 'Mona Adel',
      customerPhone: '01000000000',
      companyName: 'Sample Foods',
      ownerId: 'u',
    );

CrmActivity _a(String id, String title,
        {DateTime? due, DateTime? done, String? deal, ActivityKind kind = ActivityKind.call}) =>
    CrmActivity(
        id: id,
        kind: kind,
        title: title,
        createdAt: _now,
        dueAt: due,
        doneAt: done,
        customerId: 'c1',
        customerName: 'Mona Adel',
        dealId: deal,
        dealTitle: deal == null ? null : 'Website',
        assigneeId: 'u');

Contact _c(String id, String name, LeadStatus s,
        {Lifecycle life = Lifecycle.lead, DateTime? last, int age = 1, String? source}) =>
    Contact(
        id: id,
        name: name,
        lifecycle: life,
        leadStatus: s,
        createdAt: _in(-age),
        lastContactedAt: last,
        phone: '01000000000',
        source: source,
        estimatedValue: 5000,
        company: 'Sample Foods');

class _Crm implements CrmRepository {
  List<Deal> deals = <Deal>[
    _d('new', 'Shop fittings', 8000, DealStage.fresh),
    _d('web', 'Website', 20000, DealStage.proposal, close: _in(3)),
    _d('late', 'Yearly supply', 40000, DealStage.negotiation, close: _in(-2)),
    _d('won', 'Logo', 3000, DealStage.won, won: _now),
    _d('usd', 'Export order', 900, DealStage.qualified, currency: 'USD'),
    _d('lost', 'Old deal', 100, DealStage.lost),
  ];
  List<CrmActivity> open = <CrmActivity>[
    _a('f3', 'Send samples', due: _in(4)),
    _a('f1', 'Call about the offer', due: _in(-1), deal: 'web'),
    _a('f2', 'Ask for the size', due: _in(0, 23), kind: ActivityKind.whatsapp),
    _a('f4', 'Someday'),
  ];
  final List<String> calls = <String>[];
  Failure? fails;
  bool? mine;

  @override
  Future<Either<Failure, List<Deal>>> getDeals({bool mine = false}) async {
    this.mine = mine;
    return fails == null ? right(deals) : left(fails!);
  }

  @override
  Future<Either<Failure, Deal>> getDeal(String id) async => right(deals.firstWhere((Deal d) => d.id == id));
  @override
  Future<Either<Failure, Deal>> saveDeal(DealDraft d, {String? id}) async {
    if (fails case final Failure f) return left(f);
    calls.add('save ${id ?? 'new'} ${d.title} ${d.value} ${d.customerId} ${d.probability}');
    final Deal saved = _d(id ?? 'made', d.title, d.value, DealStage.fresh);
    deals = <Deal>[saved, ...deals.where((Deal x) => x.id != id)];
    return right(saved);
  }

  @override
  Future<Either<Failure, DealMove>> moveDeal(String id, DealStage stage, {String? lostReason}) async {
    if (fails case final Failure f) return left(f);
    calls.add('move $id ${stage.api}${lostReason == null ? '' : ' $lostReason'}');
    final Deal old = deals.firstWhere((Deal d) => d.id == id);
    final Deal next = _d(id, old.title, old.value, stage);
    deals = <Deal>[for (final Deal d in deals) d.id == id ? next : d];
    return right((deal: next, tasksCreated: stage == DealStage.won ? 3 : 0, projectCreated: stage == DealStage.won));
  }

  @override
  Future<Either<Failure, String>> invoiceDeal(String id) async => right('inv-$id');
  @override
  Future<Either<Failure, Unit>> deleteDeal(String id) async {
    calls.add('delete $id');
    return right(unit);
  }

  @override
  Future<Either<Failure, List<CrmActivity>>> getHistory({String? dealId, String? customerId}) async =>
      right(<CrmActivity>[
        if (dealId != 'new') _a('f1', 'Call about the offer', due: _in(1)),
        _a('h', 'Meeting', done: _in(-3), kind: ActivityKind.meeting),
      ]);
  @override
  Future<Either<Failure, List<CrmActivity>>> getFollowUps({bool mine = false}) async => right(open);
  @override
  Future<Either<Failure, Unit>> addActivity(ActivityLink link, ActivityKind kind, String title,
      {String? body, DateTime? dueAt}) async {
    if (dueAt != null && fails != null) return left(fails!);
    calls.add('add ${link.customerId} ${kind.api} ${dueAt == null ? 'done' : 'due'}');
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setDone(String id, {required bool done}) async {
    if (fails case final Failure f) return left(f);
    calls.add('done $id');
    open = open.where((CrmActivity a) => a.id != id).toList();
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> reschedule(String id, DateTime dueAt) async {
    calls.add('later $id ${dueAt.difference(DateTime(_now.year, _now.month, _now.day)).inHours ~/ 24}');
    return right(unit);
  }

  final List<Contact> people = <Contact>[
    _c('c1', 'Mona Adel', LeadStatus.contacted, last: _in(-1), source: 'instagram'),
    _c('c2', 'Karim Samir', LeadStatus.fresh, age: 5, source: 'walk_in'),
    _c('c3', 'Not Buying', LeadStatus.unqualified),
  ];
  @override
  Future<Either<Failure, List<Contact>>> getContacts({Lifecycle? lifecycle}) async => right(people);
  @override
  Future<Either<Failure, Contact>> getContact(String id) async => right(people.firstWhere((Contact c) => c.id == id));
  @override
  Future<Either<Failure, Contact>> saveLead(LeadDraft d, {String? id}) async {
    calls.add('lead ${id ?? 'new'} ${d.name} ${d.phone}');
    return right(people.first);
  }

  @override
  Future<Either<Failure, Unit>> setLeadStatus(String id, LeadStatus s) async {
    calls.add('status $id ${s.api}');
    return right(unit);
  }

  @override
  Future<Either<Failure, String?>> qualifyLead(String id,
      {String? company, String? dealTitle, double? dealValue, DateTime? expectedClose}) async {
    calls.add('qualify $id $dealTitle $dealValue');
    return right(dealTitle == null ? null : 'web');
  }

  @override
  Future<Either<Failure, SalesOverview>> getOverview() => throw UnimplementedError();

  @override
  Future<Either<Failure, Map<String, String>>> getPeople() async => right(<String, String>{'u': 'Sara'});
}

class _Consents implements ConsentRepository {
  Consents now = <ConsentChannel, Consent>{
    ConsentChannel.whatsapp: Consent(granted: true, at: DateTime(2026, 12, 12)),
    ConsentChannel.messenger: Consent(granted: false, at: DateTime(2026, 12, 20), byStop: true),
  };
  final List<(ConsentChannel, bool)> saved = <(ConsentChannel, bool)>[];
  Failure? fails;
  @override
  Future<Either<Failure, Consents>> get(String customerId) async => right(now);
  @override
  Future<Either<Failure, Consents>> add(String customerId, ConsentChannel channel, {required bool granted}) async {
    if (fails case final Failure f) return left(f);
    saved.add((channel, granted));
    return right(
        now = <ConsentChannel, Consent>{...now, channel: Consent(granted: granted, at: DateTime(2026, 12, 30))});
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
  Set<String> write = <String>{'crm', 'invoices'};
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async =>
      right(WorkspaceAccess(role: role, businessName: 'Sample', modules: const <String>{'crm'}, writable: write));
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
  final GetIt g = GetIt.instance;
  late _Crm crm;
  late _Workspace workspace;
  late _Consents consents;
  setUpAll(_loadFonts);
  setUp(() async {
    await g.reset();
    crm = _Crm();
    workspace = _Workspace();
    consents = _Consents();
    g
      ..registerSingleton<CrmRepository>(crm)
      ..registerSingleton<ConsentRepository>(consents)
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerCrmUseCases(g);
  });
  tearDownAll(g.reset);

  Finder t(String s) => find.textContaining(s);
  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final Finder f = find.descendant(
        of: find.byWidgetPredicate(
            (Widget w) => (w is RqField && w.label == label) || (w is RqMoneyField && w.label == label)),
        matching: find.byType(EditableText));
    await tester.ensureVisible(f.first);
    await tester.enterText(f.first, text);
    await tester.pumpAndSettle();
  }

  Future<void> rest(WidgetTester tester) => tester.pumpAndSettle(const Duration(seconds: 5));

  group('offers', () {
    Finder switchOf(String channel) => find.descendant(
        of: find.ancestor(of: find.text(channel), matching: find.byType(MergeSemantics)).first,
        matching: find.byType(Switch));

    test('the newest answer counts, and a stop is known', () {
      final Consents c = consentsFromJson(<String, dynamic>{
        'latest': <String, dynamic>{},
        'history': <dynamic>[
          for (final (String ch, bool yes, String source, String at) in <(String, bool, String, String)>[
            ('whatsapp', false, 'opt_out', '2026-12-20T10:00:00Z'),
            ('whatsapp', true, 'in_person', '2026-12-10T10:00:00Z'),
            ('email', true, 'form', '2026-12-01T10:00:00Z'),
            ('sms', true, 'form', '2026-12-01T10:00:00Z'),
          ])
            <String, dynamic>{'channel': ch, 'granted': yes, 'source': source, 'created_at': at},
        ],
      });
      expect(c.keys, <ConsentChannel>[ConsentChannel.whatsapp, ConsentChannel.email]);
      expect((c[ConsentChannel.whatsapp]!.granted, c[ConsentChannel.whatsapp]!.byStop), (false, true));
    });

    testWidgets('a yes is saved, and a customer who wrote stop is asked about first', (WidgetTester tester) async {
      await _pump(tester, '/people/c1');
      await tester.scrollUntilVisible(find.text('Email'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('Said yes · Dec 12, 2026'), findsOneWidget);
      expect(find.text('Wrote "stop" · Dec 20, 2026'), findsOneWidget);
      await _save(tester, 'consent_en');
      await tap(tester, switchOf('Messenger'));
      expect(consents.saved, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(consents.saved, isEmpty);
      await tap(tester, switchOf('Messenger'));
      await tester.tap(find.text('They said yes'));
      await tester.pumpAndSettle();
      expect(consents.saved, <(ConsentChannel, bool)>[(ConsentChannel.messenger, true)]);
      await rest(tester);
      consents.fails = const NetworkFailure();
      await tap(tester, switchOf('Email'));
      expect(tester.widget<Switch>(switchOf('Email')).value, isFalse);
      await rest(tester);
    });

    testWidgets('who may not edit sees it, another role does not', (WidgetTester tester) async {
      workspace.write = <String>{};
      await _pump(tester, '/people/c1', lang: 'ar', mode: ThemeMode.light, text: 1.6);
      await tester.scrollUntilVisible(find.text('ماسنجر'), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.widget<Switch>(switchOf('ماسنجر')).onChanged, isNull);
      await _save(tester, 'consent_ar');
      workspace.role = WorkRole.viewer;
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, '/people/c1');
      expect(find.text('Offers and news', skipOffstage: false), findsNothing);
    });
  });

  test('reads what the server sends', () {
    final Deal d = dealFromJson(<String, dynamic>{
      'id': 'd',
      'title': 'Website',
      'value': '1500.50',
      'currency_code': 'EGP',
      'stage': 'negotiation',
      'probability': 75,
      'expected_close': '2026-12-31',
      'customer_id': 'c',
      'invoice_id': null,
      'customer': <String, dynamic>{'id': 'c', 'name': 'Mona', 'phone': ''},
      'company': null,
    });
    expect((d.value, d.stage, d.expectedClose, d.customerName, d.customerPhone),
        (1500.5, DealStage.negotiation, DateTime(2026, 12, 31), 'Mona', null));
    final Contact c = contactFromJson(<String, dynamic>{
      'id': 'c',
      'name': 'Mona',
      'lifecycle_stage': 'lead',
      'lead_status': null,
      'created_at': '2026-12-25T10:00:00Z',
      'company': 'Typed',
      'company_ref': <String, dynamic>{'id': 'x', 'name': 'Linked'},
      'estimated_value': null,
    });
    expect((c.leadStatus, c.company, c.estimatedValue), (LeadStatus.fresh, 'Linked', null));
  });

  test('the forms send what the server accepts', () {
    expect(leadToJson(const LeadDraft(name: 'M', phone: '010'), isNew: true),
        <String, dynamic>{'name': 'M', 'phone': '010', 'lifecycleStage': 'lead', 'leadStatus': 'new'});
    // Clearing a field while editing: an empty email is refused, null is not.
    final Map<String, dynamic> edit = leadToJson(const LeadDraft(name: 'M', phone: '010'), isNew: false);
    expect((edit['email'], edit['company'], edit.containsKey('lifecycleStage')), (null, '', false));
    expect(
        dealToJson(DealDraft(title: 'T', customerId: 'c', value: 5, expectedClose: DateTime(2027, 1, 3)), isNew: true),
        <String, dynamic>{
          'title': 'T',
          'customerId': 'c',
          'companyId': null,
          'value': 5.0,
          'expectedClose': '2027-01-03'
        });
  });

  test('the pipeline adds one currency, and late means the day has passed', () {
    final Pipeline p = Pipeline(crm.deals, currency: 'EGP', now: _now);
    expect((p.open, p.expected, p.wonThisMonth, p.late, p.otherCurrencies), (68000, 800 + 10000 + 30000, 3000, 1, 1));
    expect(_d('x', '', 1, DealStage.fresh, close: _in(0, 0)).isLate(_now), isFalse);
    expect(dealsInOrder(crm.deals).map((Deal d) => d.id), <String>['late', 'web', 'new', 'won', 'usd', 'lost']);
  });

  test('follow-ups fall into the right day', () {
    final FollowUps f = FollowUps(crm.open, _now);
    expect(f.overdue.map((CrmActivity a) => a.id), <String>['f1']);
    expect(f.today.map((CrmActivity a) => a.id), <String>['f2']);
    expect(f.upcoming.map((CrmActivity a) => a.id), <String>['f3', 'f4']);
    expect(nextStep(crm.open)!.id, 'f1');
  });

  testWidgets('move a deal from the list, then open it and win it', (WidgetTester tester) async {
    await _pump(tester, '/deals');
    await _save(tester, 'crm_deals_dark_en');
    expect(t('1 deal in another currency'), findsOneWidget);
    await tap(tester, find.text('Mark as won'));
    expect(crm.calls, <String>['move late won']);
    expect(t('with 3 tasks'), findsOneWidget);
    await rest(tester);
    await tap(tester, t('Website'));
    expect(t('Call about the offer'), findsWidgets);
    await _save(tester, 'crm_deal_dark_en');
    await tap(tester, find.widgetWithText(RqChip, 'Won'));
    await rest(tester);
    await tap(tester, find.text('Create invoice'));
    expect(find.text('invoice inv-web'), findsOneWidget);
    await rest(tester);
  });

  testWidgets('a lost deal needs a reason', (WidgetTester tester) async {
    await _pump(tester, '/deals/web');
    await tap(tester, find.widgetWithText(RqChip, 'Lost'));
    await tap(tester, find.text('Mark as lost'));
    expect(crm.calls, isEmpty);
    await tap(tester, find.text('No response'));
    await _save(tester, 'crm_lost_dark_en');
    await tap(tester, find.text('Mark as lost'));
    expect(crm.calls, <String>['move web lost No response']);
  });

  testWidgets('add a deal: pick the person, an error keeps the form', (WidgetTester tester) async {
    await _pump(tester, '/deals');
    await tap(tester, find.byTooltip('New deal'));
    await tap(tester, find.text('Who are you selling to?'));
    await tester.enterText(
        find.descendant(of: find.byType(RqSearchField).last, matching: find.byType(EditableText)), 'karim');
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(RqListRow), matching: t('Mona')), findsNothing);
    await tap(tester, t('Karim Samir').last);
    await type(tester, 'Deal name', 'Uniforms');
    await type(tester, 'Value', '١٢٠٠');
    crm.fails = const NetworkFailure();
    await tap(tester, find.text('Save'));
    expect(find.byType(RqInlineError), findsOneWidget);
    await _save(tester, 'crm_deal_form_dark_en');
    crm.fails = null;
    await tap(tester, find.text('Save'));
    expect(crm.calls, <String>['save new Uniforms 1200.0 c2 null']);
    expect(find.text('Next step'), findsOneWidget); // the new deal is open
  });

  testWidgets('log a call: when planning fails, trying again does not log twice', (WidgetTester tester) async {
    await _pump(tester, '/deals/web');
    await tap(tester, find.text('Log contact'));
    await _save(tester, 'crm_log_dark_en');
    crm.fails = const NetworkFailure();
    await tap(tester, find.text('Save'));
    expect(find.byType(RqInlineError), findsOneWidget);
    crm.fails = null;
    await tap(tester, find.text('Save'));
    expect(crm.calls, <String>['add c1 call done', 'add c1 follow_up due']);
    await rest(tester);
  });

  testWidgets('leads: the cold one is flagged, and qualifying opens the deal', (WidgetTester tester) async {
    await _pump(tester, '/leads', mode: ThemeMode.light);
    await _save(tester, 'crm_leads_light_en');
    expect(t('1 new lead has waited'), findsOneWidget);
    expect(t('Not Buying'), findsNothing);
    await tap(tester, t('Karim Samir'));
    await _save(tester, 'crm_person_light_en');
    await tap(tester, find.text('Qualify'));
    await type(tester, 'Deal name', 'Uniforms');
    await _save(tester, 'crm_qualify_light_en');
    await tap(tester, find.text('Qualify').last);
    expect(crm.calls, <String>['qualify c2 Uniforms 5000.0']);
    expect(find.text('Where it stands'), findsOneWidget);
    await rest(tester);
  });

  testWidgets('a new lead needs a way to reach them', (WidgetTester tester) async {
    await _pump(tester, '/leads');
    await tap(tester, find.byTooltip('New lead'));
    await type(tester, 'Full name', 'Hany');
    await tap(tester, find.text('Save'));
    expect(t('Add a phone or an email'), findsOneWidget);
    await type(tester, 'Phone or WhatsApp', '01000000001');
    await tap(tester, find.text('Save'));
    expect(crm.calls, <String>['lead new Hany 01000000001']);
  });

  testWidgets('follow-ups: tick, a refused tick comes back, change the time, open the deal',
      (WidgetTester tester) async {
    await _pump(tester, '/follow-ups');
    await _save(tester, 'crm_followups_dark_en');
    expect(find.text('2 left'), findsOneWidget);
    crm.fails = const NetworkFailure();
    await tap(tester, find.byTooltip('Mark as done').first);
    expect(find.text('2 left'), findsOneWidget);
    await rest(tester);
    crm.fails = null;
    await tap(tester, find.byTooltip('Mark as done').first);
    expect(find.text('1 left'), findsOneWidget);
    await rest(tester);
    await tap(tester, find.byTooltip('Change the time').first);
    await tap(tester, find.text('In 3 days'));
    await tap(tester, find.text('Save'));
    expect(crm.calls, <String>['done f1', 'later f2 3']);
    await rest(tester);
    await tap(tester, t('Send samples'));
    await tester.scrollUntilVisible(find.text('History'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('people who may only read get no buttons', (WidgetTester tester) async {
    workspace.write = <String>{};
    for (final String at in <String>['/deals', '/deals/web', '/leads', '/people/c1', '/follow-ups']) {
      await _pump(tester, at);
      for (final String s in <String>['Mark as won', 'Log contact', 'Qualify', 'Delete deal']) {
        expect(find.text(s), findsNothing, reason: at);
      }
      expect(find.byTooltip('Mark as done'), findsNothing, reason: at);
    }
  });

  testWidgets('a failed load can be tried again', (WidgetTester tester) async {
    crm.fails = const NetworkFailure();
    await _pump(tester, '/deals');
    expect(t('Deals did not load'), findsOneWidget);
    crm.fails = null;
    await tap(tester, find.text('Retry'));
    expect(t('Website'), findsOneWidget);
    await tap(tester, find.text('Mine'));
    expect(crm.mine, isTrue);
  });

  for (final String at in <String>['/deals', '/deals/web', '/leads', '/people/c2', '/follow-ups']) {
    testWidgets('Arabic, light, and large text fit: $at', (WidgetTester tester) async {
      await _pump(tester, at, mode: ThemeMode.light, lang: 'ar');
      await _save(tester, 'crm${at.replaceAll('/', '_')}_light_ar');
      expect(tester.takeException(), isNull);
      await _pump(tester, at, text: 1.5);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sheets fit with large text', (WidgetTester tester) async {
    await _pump(tester, '/deals/web', text: 1.5);
    await tap(tester, find.text('Follow-up').last);
    expect(find.text('In 3 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
