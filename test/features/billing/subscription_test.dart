import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:get_it/get_it.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/billing/billing_flags.dart';
import 'package:raqimo/features/billing/data/models/billing_models.dart';
import 'package:raqimo/features/billing/domain/entities/plan.dart';
import 'package:raqimo/features/billing/domain/entities/subscription.dart';
import 'package:raqimo/features/billing/domain/repositories/billing_repository.dart';
import 'package:raqimo/features/billing/domain/usecases/billing_usecases.dart';
import 'package:raqimo/features/billing/presentation/cubit/subscription_cubit.dart';
import 'package:raqimo/features/billing/presentation/cubit/subscription_state.dart';
import 'package:raqimo/features/billing/presentation/pages/subscription_page.dart';
import 'package:raqimo/features/invoices/domain/entities/invoice_quota.dart';
import 'package:raqimo/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:raqimo/features/invoices/domain/usecases/invoice_actions.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

/// GET /billing/access, as the server answers.
Map<String, dynamic> _access(String plan,
        {bool active = true, bool trial = false, bool stopped = false, int? invoices, int? team = 20}) =>
    <String, dynamic>{
      'plan': active ? plan : 'expired',
      'displayPlan': plan,
      'status': active ? (trial ? 'trialing' : 'active') : 'expired',
      'isTrial': trial,
      'isActive': active,
      'isPaused': !active,
      'trialEndsAt': null,
      'trialDaysLeft': trial ? 3 : null,
      'periodEnd': '2027-01-14T10:00:00+00:00',
      'cancelAtPeriodEnd': stopped,
      'card': active && !trial ? <String, dynamic>{'last4': '2346', 'brand': 'Visa'} : null,
      'limitations': <String, dynamic>{'invoiceLimit': invoices, 'teamMembersLimit': team},
    };

Plan _plan(String id, String en, String ar, num price) => planFromJson(<String, dynamic>{
      'id': id,
      'nameEn': en,
      'nameAr': ar,
      'priceEgp': price,
      'cardPaymentsAvailable': true,
      'featuresEn': <dynamic>['50 invoices a month', 'Core reports'],
      'featuresAr': <dynamic>['50 فاتورة شهريًا', 'التقارير الأساسية'],
    });

class _Billing implements BillingRepository {
  Map<String, dynamic> access = _access('pro');
  Failure? fails, aiFails;
  CheckoutStatus status = CheckoutStatus.pending;
  final List<String> calls = <String>[];

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async => right(<Plan>[
        _plan('starter', 'Starter', 'المبتدئ', 799),
        _plan('pro', 'Pro', 'برو', 1199),
        _plan('business', 'Business', 'أعمال', 2999)
      ]);
  @override
  Future<Either<Failure, Subscription>> getSubscription() async =>
      fails == null ? right(subscriptionFromJson(access)) : left(fails!);
  @override
  Future<Either<Failure, PlanUse>> getAiUse() async {
    calls.add('ai');
    return aiFails == null
        ? right(aiUseFromJson(<String, dynamic>{
            'allowance': <String, dynamic>{'limit': 300, 'usedToday': 270, 'remainingToday': 30}
          }))
        : left(aiFails!);
  }

  @override
  Future<Either<Failure, int>> getWhatsAppMessages() async => right(whatsAppMessagesFromJson(<String, dynamic>{
        'summary': <String, dynamic>{
          'totalUsd': 1.2,
          'rows': <dynamic>[
            <String, dynamic>{'source': 'whatsapp', 'kind': 'template', 'count': 40},
            <String, dynamic>{'source': 'whatsapp', 'kind': 'service', 'count': '14'},
            <String, dynamic>{'source': 'ai', 'kind': 'tokens', 'count': 900},
          ]
        },
      }));
  @override
  Future<Either<Failure, Checkout>> checkout(String planId) async {
    calls.add('checkout $planId');
    return right((url: 'https://pay.example/checkout', orderId: 'order-1'));
  }

  @override
  Future<Either<Failure, CheckoutStatus>> checkoutStatus(String orderId) async => right(status);
  @override
  Future<Either<Failure, Unit>> cancel() async {
    calls.add('cancel');
    access = _access('pro', stopped: true);
    return right(unit);
  }
}

class _Invoices implements InvoiceRepository {
  int? limit;
  @override
  Future<Either<Failure, InvoiceQuota>> getQuota() async =>
      right(InvoiceQuota(plan: 'pro', used: 50, limit: limit, resetsAt: '2027-01-01'));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Team implements WorkspaceRepository {
  @override
  Future<Either<Failure, List<TeamMember>>> team() async => right(const <TeamMember>[
        TeamMember(userId: 'o', role: WorkRole.owner),
        TeamMember(userId: 'a', role: WorkRole.sales),
        TeamMember(userId: 'b', role: WorkRole.cashier),
      ]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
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
  late _Billing repo;
  late _Invoices invoices;
  setUpAll(_loadFonts);
  setUp(() {
    repo = _Billing();
    invoices = _Invoices();
  });
  tearDown(GetIt.I.reset);

  SubscriptionCubit make({bool canBuy = true}) => SubscriptionCubit(
      GetPlans(repo),
      GetSubscription(repo),
      GetPlanUsage(repo, GetInvoiceQuota(invoices), GetTeam(_Team())),
      StartCheckout(repo),
      GetCheckoutStatus(repo),
      CancelSubscription(repo),
      canBuy: canBuy);

  Future<SubscriptionCubit> pump(WidgetTester tester,
      {bool canBuy = true, ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1}) async {
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(390, 844) * 2;
    addTearDown(tester.view.reset);
    final SubscriptionCubit cubit = make(canBuy: canBuy);
    GetIt.I.registerFactory<SubscriptionCubit>(() => cubit);
    await tester.pumpWidget(RepaintBoundary(
      key: _shot,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
        darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
        themeMode: mode,
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const SubscriptionPage(),
      ),
    ));
    await tester.pumpAndSettle();
    return cubit;
  }

  test('plan purchase is hidden by default (store-safe build)', () => expect(kPlanPurchaseEnabled, isFalse));

  test('checkout does nothing when purchase is disabled', () async {
    final SubscriptionCubit c = make(canBuy: false);
    await c.load();
    expect((await c.checkout('pro')).isLeft(), isTrue);
    expect(repo.calls, <String>['ai']);
    await c.close();
  });

  test('an ended plan asks for no usage; the owner takes no team place', () async {
    final SubscriptionCubit c = make();
    await c.load();
    expect((c.state as SubscriptionLoaded).usage!.team, (used: 2, limit: 20));
    expect((c.state as SubscriptionLoaded).usage!.messages, 54);
    repo.access = _access('pro', active: false);
    repo.calls.clear();
    await c.load();
    expect((c.state as SubscriptionLoaded).usage, isNull);
    expect(repo.calls, isEmpty);
    await c.close();
  });

  test('the plan changes only when the server says the payment is confirmed', () async {
    repo.access = _access('trial', active: false);
    final SubscriptionCubit c = make();
    await c.load();
    await c.checkout('pro');
    expect(await c.checkPayment(), CheckoutStatus.pending);
    expect((c.state as SubscriptionLoaded).waitingFor, 'order-1');
    repo
      ..status = CheckoutStatus.paid
      ..access = _access('pro');
    expect(await c.checkPayment(), CheckoutStatus.paid);
    expect((c.state as SubscriptionLoaded).current.isPaid, isTrue);
    expect((c.state as SubscriptionLoaded).waitingFor, isNull);
    expect(await c.checkPayment(), isNull);
    await c.close();
  });

  testWidgets('paid: usage under the card, plans only on request', (WidgetTester tester) async {
    invoices.limit = 50;
    await pump(tester);
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('Usage and limits'), findsOneWidget);
    expect(find.text('270 of 300'), findsOneWidget);
    expect(find.textContaining('Limit reached'), findsOneWidget);
    expect(find.text('Choose your plan'), findsNothing);
    await _save(tester, 'sub_paid_dark');
    await tester.scrollUntilVisible(find.text('See all plans'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('See all plans'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your plan'), findsOneWidget);
  });

  testWidgets('stop the renewal, after asking', (WidgetTester tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(find.text('Stop renewal'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Stop renewal'));
    await tester.pumpAndSettle();
    expect(repo.calls, isNot(contains('cancel')));
    await tester.tap(find.text('Stop renewal').last);
    await tester.pumpAndSettle();
    expect(repo.calls, contains('cancel'));
    expect(find.textContaining('will not renew'), findsWidgets);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('ended: no usage, plans to choose and review before paying', (WidgetTester tester) async {
    repo.access = _access('pro', active: false);
    await pump(tester, mode: ThemeMode.light, lang: 'ar');
    await _save(tester, 'sub_ended_light_ar');
    expect(find.text('الاستخدام والحدود'), findsNothing);
    expect(find.text('المبتدئ'), findsOneWidget);
    await tester.tap(find.text('اختر المبتدئ'));
    await tester.pumpAndSettle();
    await _save(tester, 'sub_review_light_ar');
    expect(find.textContaining('ادفع'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('trial: usage and plans; a part that fails is left out', (WidgetTester tester) async {
    repo
      ..access = _access('trial', trial: true, team: null)
      ..aiFails = const NetworkFailure();
    await pump(tester);
    expect(find.text('3 days left'), findsOneWidget);
    expect(find.text('AI questions today'), findsNothing);
    expect(find.text('50 · no limit'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Choose your plan'), 200, scrollable: find.byType(Scrollable).first);
  });

  testWidgets('a store build says the plan ended and sells nothing', (WidgetTester tester) async {
    repo.access = _access('pro', active: false);
    await pump(tester, canBuy: false);
    expect(find.text('Plan ended'), findsOneWidget);
    expect(find.textContaining('Choose Pro'), findsNothing);
    expect(find.textContaining('cannot be bought'), findsOneWidget);
  });

  testWidgets('waiting for the payment, large Arabic text fits', (WidgetTester tester) async {
    repo.access = _access('trial', active: false);
    final SubscriptionCubit c = await pump(tester, lang: 'ar', text: 1.5);
    await c.checkout('pro');
    await tester.pumpAndSettle();
    expect(find.text('بانتظار تأكيد الدفع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed load offers a retry', (WidgetTester tester) async {
    repo.fails = const NetworkFailure();
    await pump(tester);
    expect(find.text('Retry'), findsOneWidget);
  });
}
