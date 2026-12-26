import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit, left, right, unit;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/crm/crm_di.dart';
import 'package:raqimo/features/crm/data/models/company_models.dart';
import 'package:raqimo/features/crm/domain/entities/company.dart';
import 'package:raqimo/features/crm/domain/entities/crm.dart';
import 'package:raqimo/features/crm/domain/repositories/company_repository.dart';
import 'package:raqimo/features/crm/domain/repositories/crm_repository.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

final GetIt _it = GetIt.instance;

/// What `GET /crm/companies/:id` sends: the row, then three lists without the
/// joined names and, for activities, without `created_at`.
final Map<String, dynamic> _json = <String, dynamic>{
  'id': 'a',
  'name': 'Sample Foods',
  'industry': 'Food',
  'city': 'Cairo',
  'website': 'sample.example',
  'phone': '01000000000',
  'email': null,
  'notes': 'Pays on the first of the month.',
  'owner_user_id': 'u',
  'created_at': '2026-12-01T10:00:00Z',
  'contacts': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'p1',
      'name': 'Mona Example',
      'phone': '01000000000',
      'email': null,
      'job_title': 'Buyer',
      'lifecycle_stage': 'customer',
      'lead_status': null,
      'last_contacted_at': null
    },
  ],
  'deals': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'd1',
      'title': 'Yearly supply',
      'value': '40000.00',
      'currency_code': 'EGP',
      'stage': 'negotiation',
      'probability': 75,
      'expected_close': '2027-01-10',
      'won_at': null,
      'invoice_id': null
    },
    <String, dynamic>{
      'id': 'd2',
      'title': 'Samples',
      'value': 3000,
      'currency_code': 'EGP',
      'stage': 'won',
      'probability': 100,
      'expected_close': null,
      'won_at': '2026-12-02T10:00:00Z',
      'invoice_id': 'i'
    },
    <String, dynamic>{
      'id': 'd3',
      'title': 'Old',
      'value': 900,
      'currency_code': 'EGP',
      'stage': 'lost',
      'probability': 0,
      'expected_close': null,
      'won_at': null,
      'invoice_id': null
    },
  ],
  'activities': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'x1',
      'kind': 'call',
      'title': 'Call about the price',
      'body': null,
      'due_at': '2099-01-02T10:00:00Z',
      'done_at': null,
      'customer_id': 'p1'
    },
    <String, dynamic>{
      'id': 'x2',
      'kind': 'meeting',
      'title': 'First meeting',
      'body': 'Liked the samples',
      'due_at': null,
      'done_at': '2026-12-20T10:00:00Z',
      'customer_id': 'p1'
    },
  ],
};

class _Companies implements CompanyRepository {
  List<Company> all = const <Company>[
    Company(id: 'b', name: 'Nile Schools', industry: 'Education', city: 'Giza', people: 1, wonValue: 20000),
    Company(id: 'q', name: 'Quiet Traders'),
    Company(
        id: 'a',
        name: 'Sample Foods',
        industry: 'Food',
        city: 'Cairo',
        people: 2,
        openDeals: 1,
        openValue: 40000,
        wonValue: 3000),
    Company(id: 'c', name: 'Delta Homes', industry: 'Real estate', people: 3, openDeals: 2, openValue: 12000),
    Company(id: 'd', name: 'Blue Clinic', people: 1, openDeals: 1, openValue: 5000),
  ];
  final List<String> calls = <String>[];
  CompanyDraft? sent;
  bool refuse = false;

  Either<Failure, T> _ok<T>(T v) => refuse ? left(const NetworkFailure()) : right(v);
  @override
  Future<Either<Failure, List<Company>>> getAll() async => _ok(all);
  @override
  Future<Either<Failure, CompanyAccount>> get(String id) async => right(companyAccountFromJson(_json));
  @override
  Future<Either<Failure, Company>> save(CompanyDraft draft, {String? id}) async {
    calls.add('save:$id');
    sent = draft;
    return _ok(Company(id: id ?? 'n', name: draft.name));
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    calls.add('delete:$id');
    return _ok(unit);
  }

  @override
  Future<Either<Failure, Unit>> addPerson(String personId, Company company) async {
    calls.add('person:$personId:${company.name}');
    return _ok(unit);
  }
}

class _Crm implements CrmRepository {
  DealDraft? deal;
  ActivityLink? link;
  static final Contact _known = Contact(
      id: 'k',
      name: 'Omar Example',
      lifecycle: Lifecycle.customer,
      leadStatus: LeadStatus.qualified,
      createdAt: DateTime(2026));
  @override
  Future<Either<Failure, List<Contact>>> getContacts({Lifecycle? lifecycle}) async => right(<Contact>[_known]);
  @override
  Future<Either<Failure, Contact>> saveLead(LeadDraft draft, {String? id}) async => right(_known);
  @override
  Future<Either<Failure, Deal>> saveDeal(DealDraft d, {String? id}) async {
    deal = d;
    return right(companyAccountFromJson(_json).deals.first);
  }

  @override
  Future<Either<Failure, Unit>> addActivity(ActivityLink link, ActivityKind kind, String title,
      {String? body, DateTime? dueAt}) async {
    this.link = link;
    return right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Ws implements WorkspaceRepository {
  _Ws(this.role);
  final WorkRole role;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role,
      businessName: 'Demo',
      modules: const <String>{'crm'},
      writable: <String>{if (role != WorkRole.viewer) 'crm'}));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Biz extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Biz() : super(const BusinessContextInitial());
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

late _Companies _companies;
late _Crm _crm;

Future<void> _setUp({WorkRole role = WorkRole.owner}) async {
  await _it.reset();
  _companies = _Companies();
  _crm = _Crm();
  _it
    ..registerSingleton<CompanyRepository>(_companies)
    ..registerSingleton<CrmRepository>(_crm)
    ..registerSingleton<GetWorkspaceAccess>(GetWorkspaceAccess(_Ws(role)))
    ..registerSingleton<BusinessContextCubit>(_Biz());
  registerCrmUseCases(_it);
}

Widget _app(String at, {String lang = 'en', bool dark = true, double text = 1}) =>
    routedScreen(GoRouter(initialLocation: at, routes: sellRoutes), lang: lang, dark: dark, text: text);

Future<void> _open(WidgetTester tester, String at) async {
  phone(tester, const Size(402, 1700));
  await shootFrame(tester, 'co_open', _app(at));
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _quiet(WidgetTester tester) => tester.pump(const Duration(seconds: 6));

void main() {
  setUpAll(loadScreenFonts);

  test('an account adds up its own deals; lost ones count nowhere', () {
    final CompanyAccount a = companyAccountFromJson(_json);
    expect(a.company.openDeals, 1);
    expect(a.company.openValue, 40000);
    expect(a.company.wonValue, 3000);
    expect(a.onlyPerson!.name, 'Mona Example');
    expect(nextStep(a.history)!.id, 'x1');
  });

  test('the form sends every field, an empty one as empty text', () {
    expect(companyToJson(const CompanyDraft(name: 'A', city: 'Cairo')), <String, dynamic>{
      'name': 'A',
      'industry': '',
      'website': '',
      'phone': '',
      'email': '',
      'city': 'Cairo',
      'notes': '',
    });
  });

  test('the biggest come first; one buyer alone says nothing', () {
    final List<Company> all = _Companies().all;
    expect(companiesInOrder(all).map((Company c) => c.id), <String>['a', 'b', 'c', 'd', 'q']);
    final List<({Company company, double part})> top = biggestCompanies(all);
    expect(top.map((({Company company, double part}) t) => t.company.id), <String>['a', 'b', 'c']);
    expect(top.first.part, closeTo(43 / 80, 1e-9));
    expect(biggestCompanies(all.take(2).toList()), isEmpty);
  });

  test('only web addresses become links', () {
    expect(websiteLink('sample.example').toString(), 'https://sample.example');
    expect(websiteLink('javascript://alert.x'), isNull);
    expect(websiteLink('ask Mona'), isNull);
  });

  for (final (String name, String at) in <(String, String)>[('co_list', '/companies'), ('co_page', '/companies/a')]) {
    testWidgets('$name fits: dark, light Arabic, small with large text', (WidgetTester tester) async {
      await _setUp();
      phone(tester);
      await shootFrame(tester, '${name}_en', _app(at));
      await tester.pumpWidget(const SizedBox());
      await shootFrame(tester, '${name}_ar', _app(at, lang: 'ar', dark: false));
      await tester.pumpWidget(const SizedBox());
      phone(tester, const Size(320, 640));
      await shootFrame(tester, '${name}_big', _app(at, text: 1.5));
      for (int i = 0; i < 8; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -450), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('a chip and the search narrow the list', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, '/companies');
    await _tap(tester, find.textContaining('No deals ·'));
    expect(find.textContaining('Quiet Traders'), findsOneWidget);
    expect(find.textContaining('Real estate'), findsNothing);
    await tester.enterText(find.byType(TextField), 'nile');
    await tester.pump();
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('a new company is saved and opens', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, '/companies');
    await _tap(tester, find.byIcon(Icons.add_business_outlined));
    await tester.enterText(find.byType(TextField).at(1), 'New Buyer');
    await tester.pump();
    await saveShot(tester, 'co_form');
    await _tap(tester, find.widgetWithText(RqButton, 'Save'));
    expect(_companies.sent!.name, 'New Buyer');
    expect(find.text('Yearly supply'), findsNothing);
    expect(find.textContaining('Yearly supply'), findsOneWidget);
  });

  testWidgets('a new deal starts with the company and its only person', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, '/companies/a');
    await _tap(tester, find.widgetWithText(RqButton, 'New deal'));
    await tester.enterText(find.byType(TextField).first, 'Second order');
    await tester.pump();
    await _tap(tester, find.widgetWithText(RqButton, 'Save'));
    expect(_crm.deal!.companyId, 'a');
    expect(_crm.deal!.customerId, 'p1');
  });

  testWidgets('someone known is added to the company', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, '/companies/a');
    await _tap(tester, find.text('Add a person'));
    await saveShot(tester, 'co_person');
    await _tap(tester, find.text('Someone you already have'));
    await _tap(tester, find.textContaining('Omar Example'));
    expect(_companies.calls, <String>['person:k:Sample Foods']);
    await _quiet(tester);
  });

  testWidgets('deleting asks first and goes back', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, '/companies');
    await _tap(tester, find.textContaining('Delta Homes').last);
    await _tap(tester, find.widgetWithText(RqButton, 'Delete company'));
    expect(_companies.calls, isEmpty);
    await _tap(tester, find.text('Delete'));
    expect(_companies.calls, <String>['delete:a']);
    expect(find.text('Companies'), findsOneWidget);
    await _quiet(tester);
  });

  testWidgets('a viewer reads and changes nothing', (WidgetTester tester) async {
    await _setUp(role: WorkRole.viewer);
    await _open(tester, '/companies/a');
    expect(find.text('Add a person'), findsNothing);
    expect(find.widgetWithText(RqButton, 'Delete company'), findsNothing);
    expect(find.byType(RqActionBar), findsNothing);
  });

  testWidgets('no connection: says so and tries again', (WidgetTester tester) async {
    await _setUp();
    _companies.refuse = true;
    await _open(tester, '/companies');
    expect(find.text('Companies did not load'), findsOneWidget);
    _companies.refuse = false;
    await _tap(tester, find.text('Try again').evaluate().isEmpty ? find.byType(RqButton) : find.text('Try again'));
    expect(find.textContaining('Nile Schools'), findsWidgets);
  });
}
