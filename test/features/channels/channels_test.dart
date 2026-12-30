import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/push/notification_route.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/channels/channels_di.dart';
import 'package:raqimo/features/channels/data/channels_models.dart';
import 'package:raqimo/features/channels/domain/channels.dart';
import 'package:raqimo/features/channels/domain/channels_repository.dart';
import 'package:raqimo/features/channels/presentation/pages/ads_page.dart';
import 'package:raqimo/features/channels/presentation/pages/channels_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

const String _status = '''
{"configured":true,"aiAgent":true,"channels":[
 {"id":"wa","platform":"whatsapp","name":"Sample Shop","handle":"+20 100 000 0000","status":"active","ai_mode":"suggest","ai_instructions":"Open 9 to 9"},
 {"id":"fb","platform":"messenger","name":"Sample Page","status":"error","last_error":"Error validating access token","last_error_code":"token_expired","ai_mode":"off"},
 {"id":"ig","platform":"instagram","name":"sample.shop","handle":"@sample.shop","status":"disconnected","ai_mode":"off"}]}''';

const String _ads = '''
{"connected":true,"adsPermission":true,"campaigns":[
 {"account":"Shop ads","currency":"EGP","id":"1","name":"Winter offer","spend":1500.5,"reach":9000,"clicks":320,"leads":12,"conversations":30,"costPerLead":125.04},
 {"account":"Export","currency":"USD","id":"2","name":"Gulf","spend":40,"reach":800,"clicks":11,"leads":0,"conversations":2,"costPerLead":null}],
 "attribution":[{"source":"instagram_ads","leads":14,"qualified":6,"wonValue":8200},{"source":"walk_in","leads":3,"qualified":1,"wonValue":0}]}''';

Map<String, dynamic> _json(String s) => jsonDecode(s) as Map<String, dynamic>;

class _Channels implements ChannelsRepository {
  Failure? fails;
  Map<String, dynamic> status = _json(_status);
  Map<String, dynamic> ads = _json(_ads);
  final List<String> calls = <String>[];

  Future<Either<Failure, T>> _give<T>(T value, [String? call]) async {
    if (call != null) calls.add(call);
    return fails == null ? right(value) : left(fails!);
  }

  @override
  Future<Either<Failure, ChannelList>> getChannels() => _give(channelListFromJson(status));
  @override
  Future<Either<Failure, Unit>> setAi(String id, AiMode mode, String? words) =>
      _give(unit, 'ai $id ${mode.name} $words');
  @override
  Future<Either<Failure, FirstQuestions>> getQuestions(String id) => _give(questionsFromJson(<String, dynamic>{
        'questions': <String>['Where are you?'],
        'suggested': <String, dynamic>{
          'en': <String>['What do you sell?', 'How much is delivery?'],
          'ar': <String>['بتبيعوا إيه؟'],
        },
      }));
  @override
  Future<Either<Failure, Unit>> setQuestions(String id, List<String> q) => _give(unit, 'questions $id $q');
  @override
  Future<Either<Failure, ChannelCatalogue>> getCatalogue(String id) => _give(catalogueFromJson(<String, dynamic>{
        'catalogId': null,
        'visible': false,
        'feedUrl': 'https://example.test/feed',
        'products': 12,
        'ready': 9,
        'withoutPicture': 2,
        'withoutPrice': 1,
        'found': <Map<String, dynamic>>[
          <String, dynamic>{'id': '778899', 'name': 'Shop list'}
        ],
      }));
  @override
  Future<Either<Failure, Unit>> setCatalogue(String id, String? number, {required bool shown}) =>
      _give(unit, 'catalogue $id $number $shown');
  @override
  Future<Either<Failure, AdsReport>> getAds(int days) => _give(adsFromJson(ads, days), 'ads $days');
}

class _Workspace implements WorkspaceRepository {
  WorkRole role = WorkRole.owner;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role, businessName: 'Sample', modules: const <String>{'crm'}, writable: const <String>{'crm'}));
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

void main() {
  final GetIt g = GetIt.instance;
  late _Channels repo;
  late _Workspace workspace;
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  setUp(() async {
    await g.reset();
    repo = _Channels();
    workspace = _Workspace();
    g
      ..registerSingleton<ChannelsRepository>(repo)
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerChannelUseCases(g);
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(g.reset);

  Future<void> open(WidgetTester tester, Widget page) async {
    phone(tester, const Size(402, 1500));
    await tester.pumpWidget(screen(page));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('money of two currencies is never added up', () {
    final AdsReport r = adsFromJson(_json(_ads), 30);
    expect(r.spent, <String, double>{'EGP': 1500.5, 'USD': 40});
    expect((r.leads, r.chats, r.clicks), (12, 32, 331));
    expect(r.campaigns.last.costPerLead, isNull);
  });

  test("Meta's free number is told apart", () {
    Channel number(String handle) => channelFromJson(
        <String, dynamic>{'id': 'x', 'platform': 'whatsapp', 'name': 'n', 'handle': handle, 'status': 'active'});
    expect(number('+1 555-010-2030').isTestNumber, isTrue);
    expect(number('+20 155 501 0203').isTestNumber, isFalse);
  });

  test('a notice about a channel opens the channels', () {
    expect(notificationRoute(route: 'social-channels'), '/channels');
  });

  testWidgets('a broken channel comes first and says why', (WidgetTester tester) async {
    await open(tester, const ChannelsPage());
    expect(find.text('Needs attention'), findsNWidgets(2));
    expect(find.text('The sign-in to Meta has run out. Connect again.'), findsOneWidget);
    expect(find.textContaining('This channel is disconnected'), findsOneWidget);
    expect(tester.getTopLeft(find.textContaining('Sample Page')).dy,
        lessThan(tester.getTopLeft(find.textContaining('Sample Shop')).dy));
    // Only the one that works can be changed, and only WhatsApp has a catalogue.
    expect(find.text('First questions'), findsOneWidget);
    expect(find.text('WhatsApp catalogue'), findsOneWidget);
  });

  testWidgets('others see the state and change nothing', (WidgetTester tester) async {
    workspace.role = WorkRole.sales;
    await open(tester, const ChannelsPage());
    expect(find.text('Connected'), findsOneWidget);
    for (final String action in <String>['First questions', 'WhatsApp catalogue', 'Add a channel']) {
      expect(find.text(action), findsNothing);
    }
    expect(find.text('Connect Meta again'), findsNothing);
    await tester.tap(find.text('Suggests'));
    await tester.pumpAndSettle();
    expect(find.text('Answers by itself'), findsNothing);
  });

  testWidgets('the AI changes only once the server saved it', (WidgetTester tester) async {
    await open(tester, const ChannelsPage());
    await tap(tester, find.text('Suggests'));
    await tap(tester, find.text('Answers by itself'));
    expect(repo.calls, isEmpty);
    repo.fails = const NetworkFailure();
    await tap(tester, find.text('Save'));
    expect(find.text('Save'), findsOneWidget, reason: 'the sheet stays with what was chosen');
    repo.fails = null;
    await tap(tester, find.text('Save'));
    expect(find.text('Save'), findsNothing);
    expect(repo.calls.last, 'ai wa auto Open 9 to 9');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('first questions: the suggested ones, without empty lines', (WidgetTester tester) async {
    await open(tester, const ChannelsPage());
    await tap(tester, find.text('First questions'));
    expect(find.text('Where are you?'), findsOneWidget);
    await tap(tester, find.text("Use Raqimo's suggestions"));
    await tap(tester, find.text('Save on Meta'));
    expect(repo.calls, <String>['questions wa [What do you sell?, How much is delivery?]']);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the catalogue: what is missing, and a number that can be one', (WidgetTester tester) async {
    await open(tester, const ChannelsPage());
    await tap(tester, find.text('WhatsApp catalogue'));
    expect(find.text('9 of 12 products are ready'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(repo.calls, isEmpty);
    await tap(tester, find.textContaining('Shop list'));
    await tap(tester, find.text('Save'));
    expect(repo.calls, <String>['catalogue wa 778899 true']);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('ads: numbers, periods, and how to allow them', (WidgetTester tester) async {
    await open(tester, const AdsPage());
    expect(find.textContaining(RegExp('EGP 1,500.50.*·.*USD 40')), findsOneWidget);
    expect(find.textContaining('125.04'), findsOneWidget);
    expect(find.text('Instagram ads'), findsOneWidget);
    repo.ads = <String, dynamic>{'connected': true, 'adsPermission': false};
    await tap(tester, find.text('90 days'));
    expect(repo.calls, <String>['ads 30', 'ads 90']);
    expect(find.textContaining('choose your ad account too'), findsOneWidget);
    expect(find.text('No new customers in the last 90 days'), findsOneWidget);
  });

  testWidgets('an accountant cannot connect', (WidgetTester tester) async {
    workspace.role = WorkRole.accountant;
    repo.ads = <String, dynamic>{'connected': false};
    await open(tester, const AdsPage());
    expect(find.textContaining('Connect Meta to see'), findsOneWidget);
    expect(find.text('Connect with Meta'), findsNothing);
  });

  testWidgets('offline has a way back', (WidgetTester tester) async {
    repo.fails = const NetworkFailure();
    await open(tester, const ChannelsPage());
    repo.fails = null;
    await tap(tester, find.text('Retry'));
    expect(find.text('Connected'), findsOneWidget);
  });

  for (final (String look, String lang, bool dark, double text) in <(String, String, bool, double)>[
    ('en_dark', 'en', true, 1),
    ('ar_light', 'ar', false, 1),
    ('ar_big', 'ar', false, 1.6),
  ]) {
    for (final (String name, Widget page) in <(String, Widget)>[
      ('channels', const ChannelsPage()),
      ('ads', const AdsPage()),
    ]) {
      testWidgets('$name $look', (WidgetTester tester) async {
        phone(tester, Size(402, text > 1 ? 1700 : 1150));
        setNumberLanguage(lang);
        await shootFrame(tester, '${name}_$look', screen(page, lang: lang, dark: dark, text: text));
        expect(tester.takeException(), isNull);
        await saveShot(tester, '${name}_$look');
        if (name == 'ads') return;
        await tap(tester, find.byIcon(Icons.shopping_bag_outlined));
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'catalogue_$look');
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tap(tester, find.byIcon(Icons.auto_awesome_outlined).last);
        expect(tester.takeException(), isNull);
        await saveShot(tester, 'ai_$look');
      });
    }
  }
}
