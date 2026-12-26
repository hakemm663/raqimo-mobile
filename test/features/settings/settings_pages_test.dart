import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit, left, right, unit;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/settings/cubit/locale_cubit.dart';
import 'package:raqimo/core/settings/cubit/theme_cubit.dart';
import 'package:raqimo/core/settings/local_settings_store.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/auth/domain/entities/app_user.dart';
import 'package:raqimo/features/auth/domain/repositories/auth_repository.dart';
import 'package:raqimo/features/auth/domain/usecases/delete_account.dart';
import 'package:raqimo/features/auth/domain/usecases/sign_out.dart';
import 'package:raqimo/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:raqimo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:raqimo/features/business_profile/domain/entities/business_profile.dart';
import 'package:raqimo/features/business_profile/domain/repositories/business_profile_repository.dart';
import 'package:raqimo/features/business_profile/domain/usecases/delete_business_logo.dart';
import 'package:raqimo/features/business_profile/domain/usecases/get_business_profile.dart';
import 'package:raqimo/features/business_profile/domain/usecases/update_business_profile.dart';
import 'package:raqimo/features/business_profile/domain/usecases/upload_business_logo.dart';
import 'package:raqimo/features/business_profile/presentation/cubit/business_profile_cubit.dart';
import 'package:raqimo/features/business_profile/presentation/pages/business_profile_page.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notification_settings_usecases.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notification_settings_cubit.dart';
import 'package:raqimo/features/notifications/presentation/pages/notification_settings_page.dart';
import 'package:raqimo/features/profile/domain/my_profile.dart';
import 'package:raqimo/features/profile/presentation/cubit/account_cubit.dart';
import 'package:raqimo/features/profile/presentation/cubit/my_profile_cubit.dart';
import 'package:raqimo/features/profile/presentation/pages/account_page.dart';
import 'package:raqimo/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:raqimo/features/profile/presentation/pages/profile_page.dart';
import 'package:raqimo/features/settings/domain/ai_brief.dart';
import 'package:raqimo/features/settings/domain/checklist.dart';
import 'package:raqimo/features/settings/domain/settings_repositories.dart';
import 'package:raqimo/features/settings/presentation/pages/checklists_page.dart';
import 'package:raqimo/features/settings/presentation/pages/currency_page.dart';
import 'package:raqimo/features/settings/presentation/pages/knowledge_page.dart';
import 'package:raqimo/features/settings/presentation/pages/security_page.dart';
import 'package:raqimo/features/settings/presentation/widgets/password_sheet.dart';
import 'package:raqimo/features/settings/settings_di.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/screens.dart';

class _Biz extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Biz()
      : super(const BusinessContextLoaded(
            businessId: 'b1', businessName: 'Demo Studio', allBusinesses: <BusinessSummary>[]));
  int refreshed = 0;
  @override
  String? get businessId => 'b1';
  @override
  Future<void> refresh() async => refreshed++;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Ws implements WorkspaceRepository {
  _Ws(this.role);
  final WorkRole role;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(
      WorkspaceAccess(role: role, businessName: 'Demo Studio', modules: const <String>{}, writable: const <String>{}));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Auth implements AuthRepository {
  _Auth(this.user);
  final AppUser user;
  final List<String> calls = <String>[];
  PasswordChange answer = PasswordChange.done;
  @override
  Stream<AppUser?> watchAuthState() => Stream<AppUser?>.value(user);
  @override
  Future<Either<Failure, PasswordChange>> changePassword({required String? current, required String next}) async {
    calls.add('password:$current');
    return right(answer);
  }

  @override
  Future<Either<Failure, Unit>> signOutOthers() async {
    calls.add('others');
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> unlinkGoogle() async {
    calls.add('unlink');
    return right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Me implements MyProfileRepository {
  _Me(this.role);
  final WorkRole role;
  @override
  Future<Either<Failure, MyProfile>> get() async => right(MyProfile(
      name: 'Sara Example', phone: '01000000000', email: 'sara@example.com', roles: <String, WorkRole>{'b1': role}));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Profile implements BusinessProfileRepository {
  Map<String, dynamic>? sent;
  static const BusinessProfile now = BusinessProfile(
      id: 'b1',
      name: 'Demo Studio',
      nameAr: 'استوديو تجريبي',
      ownerName: 'Sara Example',
      defaultCurrency: 'EGP',
      defaultVatRate: 14);
  @override
  Future<Either<Failure, BusinessProfile>> getProfile(String id) async => right(now);
  @override
  Future<Either<Failure, BusinessProfile>> updateProfile(String id, Map<String, dynamic> payload) async {
    sent = payload;
    return right(now);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Brain implements KnowledgeRepository {
  AiBrief brief = AiBrief(
    website: 'https://demo.example',
    about: 'We design kitchens in Cairo and deliver within two weeks.',
    questions: const <LeadQuestion>[
      LeadQuestion(key: 'q_budget', question: 'What is your budget?', required: true),
      LeadQuestion(key: 'q_when', question: 'When do you need it?'),
    ],
    status: KnowledgeStatus.ready,
    pages: 12,
    learnedAt: DateTime(2026, 12, 20),
  );
  ({AiBrief brief, bool withAutonomy})? saved;
  final List<String> calls = <String>[];
  @override
  Future<Either<Failure, AiBrief>> getBrief() async => right(brief);
  @override
  Future<Either<Failure, List<KnowledgeItem>>> getItems() async => right(<KnowledgeItem>[
        const KnowledgeItem(
            id: '1',
            title: 'About us',
            kind: KnowledgeKind.page,
            excerpt: 'Kitchens since 2015.',
            source: 'https://demo.example/about'),
        const KnowledgeItem(
            id: '2', title: 'Return policy', kind: KnowledgeKind.policy, source: 'https://demo.example/returns'),
        const KnowledgeItem(
            id: '3', title: 'Opening hours', kind: KnowledgeKind.manual, excerpt: '10 to 6, closed on Friday'),
        for (int i = 4; i < 9; i++)
          KnowledgeItem(id: '$i', title: 'Kitchen $i', kind: KnowledgeKind.product, source: 'https://demo.example/$i'),
      ]);
  @override
  Future<Either<Failure, AiBrief>> saveBrief(AiBrief b, {required bool withAutonomy}) async {
    saved = (brief: b, withAutonomy: withAutonomy);
    return right(brief = b);
  }

  @override
  Future<Either<Failure, Unit>> learn(String website) async {
    calls.add('learn:$website');
    brief = brief.copyWith(status: KnowledgeStatus.learning);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> addNote({required String title, required String text}) async {
    calls.add('note:$title');
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeItem(String id) async {
    calls.add('remove:$id');
    return right(unit);
  }
}

class _Lists implements ChecklistRepository {
  List<Checklist> all = const <Checklist>[
    Checklist(id: 'c1', name: 'New website project', steps: <ChecklistStep>[
      ChecklistStep(title: 'Welcome call with the customer', role: WorkRole.sales),
      ChecklistStep(title: 'Collect logo and texts', dueDays: 1),
      ChecklistStep(title: 'First design', dueDays: 4),
      ChecklistStep(title: 'Customer approves', dueDays: 6),
      ChecklistStep(title: 'Go live', dueDays: 14),
    ]),
    Checklist(
        id: 'c2',
        name: 'After payment',
        trigger: ChecklistTrigger.invoicePaid,
        active: false,
        steps: <ChecklistStep>[
          ChecklistStep(title: 'Send a thank-you message'),
        ]),
  ];
  Checklist? saved;
  final List<String> calls = <String>[];
  bool refuse = false;
  @override
  Future<Either<Failure, List<Checklist>>> getAll() async => right(all);
  @override
  Future<Either<Failure, Unit>> save(Checklist list) async {
    saved = list;
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> setActive(String id, {required bool active}) async {
    calls.add('$id:$active');
    return refuse ? left(const NetworkFailure()) : right(unit);
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    calls.add('delete:$id');
    return right(unit);
  }

  @override
  Future<Either<Failure, int>> addSuggested() async {
    calls.add('suggested');
    return right(3);
  }
}

class _Notif implements NotificationsRepository {
  @override
  Future<bool> isOsPermissionGranted() async => false;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

late _Brain _brain;
late _Lists _lists;
late _Auth _auth;
late _Profile _profile;
late _Biz _biz;

Future<void> _setUp(
    {WorkRole role = WorkRole.owner, List<String> providers = const <String>['email', 'google']}) async {
  await getIt.reset();
  SharedPreferences.setMockInitialValues(<String, Object>{});
  PackageInfo.setMockInitialValues(
      appName: 'Raqimo', packageName: 'x', version: '2.0.0', buildNumber: '1', buildSignature: '');
  final LocalSettingsStore store = LocalSettingsStore(await SharedPreferences.getInstance());
  _brain = _Brain();
  _lists = _Lists();
  _auth = _Auth(AppUser(id: 'u1', email: 'sara@example.com', displayName: 'Sara Example', providers: providers));
  _profile = _Profile();
  _biz = _Biz();
  final _Me me = _Me(role);
  getIt
    ..registerSingleton<BusinessContextCubit>(_biz)
    ..registerSingleton<LocalSettingsStore>(store)
    ..registerSingleton<GetWorkspaceAccess>(GetWorkspaceAccess(_Ws(role)))
    ..registerSingleton<KnowledgeRepository>(_brain)
    ..registerSingleton<ChecklistRepository>(_lists)
    ..registerSingleton<AuthRepository>(_auth)
    ..registerFactory<MyProfileCubit>(() => MyProfileCubit(GetMyProfile(me), UpdateMyProfile(me)))
    ..registerFactory<AccountCubit>(
        () => AccountCubit(GetBusinessProfile(_profile), UpdateBusinessProfile(_profile), DeleteAccount(_auth)))
    ..registerFactory<BusinessProfileCubit>(() => BusinessProfileCubit(GetBusinessProfile(_profile),
        UpdateBusinessProfile(_profile), UploadBusinessLogo(_profile), DeleteBusinessLogo(_profile)))
    ..registerFactory<NotificationSettingsCubit>(() => NotificationSettingsCubit(
        GetNotificationSettings(store, _Notif()),
        UpdateNotificationMaster(store, RegisterPushDevice(_Notif()), UnregisterPushDevice(_Notif())),
        UpdateNotificationType(store)));
  registerSettingsCubits(getIt);
}

Widget _app(Widget page, {String lang = 'en', bool dark = true, double text = 1}) => MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>(create: (_) => AuthCubit(WatchAuthState(_auth), SignOut(_auth))),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(getIt<LocalSettingsStore>())),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(getIt<LocalSettingsStore>())),
      ],
      child: screen(page, lang: lang, dark: dark, text: text),
    );

const Map<String, Widget> _pages = <String, Widget>{
  'set_hub': ProfilePage(),
  'set_account': AccountPage(),
  'set_business': BusinessProfilePage(),
  'set_knowledge': KnowledgePage(),
  'set_checklists': ChecklistsPage(),
  'set_currency': CurrencyPage(),
  'set_security': SecurityPage(),
  'set_notif': NotificationSettingsPage(),
  'set_privacy': PrivacyPolicyPage(),
};

Future<void> _open(WidgetTester tester, Widget page) async {
  phone(tester, const Size(402, 1900));
  await shootFrame(tester, 'set_open', _app(page));
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  }
  await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.5);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// Toasts take themselves away; the test waits for it.
Future<void> _quiet(WidgetTester tester) => tester.pump(const Duration(seconds: 6));

void main() {
  setUpAll(loadScreenFonts);

  for (final MapEntry<String, Widget> p in _pages.entries) {
    testWidgets('${p.key} fits: dark, light Arabic, small with large text', (WidgetTester tester) async {
      await _setUp();
      phone(tester);
      await shootFrame(tester, '${p.key}_en', _app(p.value));
      await tester.pumpWidget(const SizedBox());
      await shootFrame(tester, '${p.key}_ar', _app(p.value, lang: 'ar', dark: false));
      await tester.pumpWidget(const SizedBox());
      phone(tester, const Size(320, 640));
      await shootFrame(tester, '${p.key}_big', _app(p.value, text: 1.5));
      final Finder list = find.byType(Scrollable);
      if (list.evaluate().isNotEmpty) {
        for (int i = 0; i < 8; i++) {
          await tester.drag(list.first, const Offset(0, -500), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull);
        }
      }
    });
  }

  testWidgets('a cashier sees no business settings', (WidgetTester tester) async {
    await _setUp(role: WorkRole.cashier);
    await _open(tester, const ProfilePage());
    expect(find.text('Business & AI knowledge'), findsNothing);
    expect(find.text('Security & access'), findsOneWidget);
  });

  group('knowledge', () {
    testWidgets('a new question is saved with the owner\'s words', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const KnowledgePage());
      await _tap(tester, find.text('Add a question').first);
      await tester.enterText(find.byType(TextField).last, 'Which city?');
      await tester.pump();
      await saveShot(tester, 'set_kb_question');
      await _tap(tester, find.widgetWithText(RqButton, 'Add'));
      await _tap(tester, find.widgetWithText(RqButton, 'Save changes'));
      expect(_brain.saved!.brief.questions.last.question, 'Which city?');
      expect(_brain.saved!.brief.questions.last.key, 'q_which_city');
      expect(_brain.saved!.withAutonomy, isFalse);
      await _quiet(tester);
    });

    testWidgets('learning shows that it reads, and a wrong address says so', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const KnowledgePage());
      await tester.enterText(find.byType(TextField).first, 'not an address');
      await _tap(tester, find.widgetWithText(RqButton, 'Learn again'));
      expect(_brain.calls, isEmpty);
      await tester.enterText(find.byType(TextField).first, 'other.example');
      await _tap(tester, find.widgetWithText(RqButton, 'Learn again'));
      expect(_brain.calls, <String>['learn:https://other.example']);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      _brain.brief = _brain.brief.copyWith(status: KnowledgeStatus.ready);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await _quiet(tester);
    });

    testWidgets('a note is added and an item forgotten after a question', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const KnowledgePage());
      await _tap(tester, find.text('Add a note'));
      await tester.enterText(find.byType(TextField).at(find.byType(TextField).evaluate().length - 2), 'Parking');
      await tester.enterText(find.byType(TextField).last, 'Free parking behind the shop');
      await tester.pump();
      await _tap(tester, find.widgetWithText(RqButton, 'Save'));
      expect(_brain.calls, <String>['note:Parking']);
      await _quiet(tester);
      await _tap(tester, find.textContaining('Opening hours'));
      await saveShot(tester, 'set_kb_item');
      await _tap(tester, find.byIcon(Icons.delete_outline_rounded));
      await _tap(tester, find.text('Forget this').last);
      expect(_brain.calls.last, 'remove:3');
    });

    testWidgets('an admin may not change how far the AI goes', (WidgetTester tester) async {
      await _setUp(role: WorkRole.admin);
      await _open(tester, const KnowledgePage());
      final Finder auto = find.byIcon(Icons.bolt_rounded);
      await _tap(tester, auto);
      expect(tester.widget<RqButton>(find.widgetWithText(RqButton, 'Save changes')).onPressed, isNull);
    });
  });

  group('checklists', () {
    testWidgets('a switch goes back when the server says no', (WidgetTester tester) async {
      await _setUp();
      _lists.refuse = true;
      await _open(tester, const ChecklistsPage());
      await _tap(tester, find.byType(Switch).first);
      expect(_lists.calls, <String>['c1:false']);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      await _quiet(tester);
    });

    testWidgets('editing: a step without a title stops it, then it is saved', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const ChecklistsPage());
      await _tap(tester, find.textContaining('After payment'));
      await saveShot(tester, 'set_cl_form');
      await _tap(tester, find.widgetWithText(RqButton, 'Add a step'));
      await _tap(tester, find.widgetWithText(RqButton, 'Save'));
      expect(_lists.saved, isNull);
      await tester.enterText(find.byType(TextField).at(4), 'Ask for a review');
      await tester.pump();
      await _tap(tester, find.widgetWithText(RqButton, 'Save'));
      expect(_lists.saved!.steps.map((ChecklistStep s) => s.title),
          <String>['Send a thank-you message', 'Ask for a review']);
      await _quiet(tester);
    });

    testWidgets('a removed step is gone, and the form fits small phones', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const ChecklistsPage());
      await _tap(tester, find.textContaining('New website project'));
      await saveShot(tester, 'set_cl_long');
      await _tap(tester, find.byIcon(Icons.close_rounded).first);
      await _tap(tester, find.widgetWithText(RqButton, 'Save'));
      expect(_lists.saved!.steps.first.title, 'Collect logo and texts');
      await _quiet(tester);
    });

    testWidgets('no lists yet: the suggested ones are one tap away', (WidgetTester tester) async {
      await _setUp();
      _lists.all = const <Checklist>[];
      await _open(tester, const ChecklistsPage());
      await _tap(tester, find.byType(RqButton));
      expect(_lists.calls, <String>['suggested']);
      await _quiet(tester);
    });
  });

  testWidgets('currency and VAT are saved and the rest stays', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, const CurrencyPage());
    await _tap(tester, find.text('SAR'));
    await _tap(tester, find.textContaining('15%'));
    await _tap(tester, find.widgetWithText(RqButton, 'Save changes'));
    expect(_profile.sent!['defaultCurrency'], 'SAR');
    expect(_profile.sent!['defaultVatRate'], 15);
    expect(_profile.sent!['name'], 'Demo Studio');
    expect(_biz.refreshed, 1);
    await _quiet(tester);
  });

  group('security', () {
    testWidgets('a wrong current password is said at its field', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const SecurityPage());
      await _tap(tester, find.text('Change password'));
      final Finder fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Old-pass-1');
      await tester.enterText(fields.at(1), 'New-pass-1');
      await tester.enterText(fields.at(2), 'New-pass-1');
      await tester.pump();
      await saveShot(tester, 'set_password');
      _auth.answer = PasswordChange.wrongCurrent;
      await _tap(tester, find.widgetWithText(RqButton, 'Change password'));
      expect(find.text("Your current password isn't right."), findsOneWidget);
      _auth.answer = PasswordChange.done;
      await _tap(tester, find.widgetWithText(RqButton, 'Change password'));
      expect(find.byType(PasswordSheet), findsNothing);
      expect(find.text('Password changed'), findsOneWidget);
      await _quiet(tester);
    });

    testWidgets('Google stays while it is the only way in', (WidgetTester tester) async {
      await _setUp(providers: const <String>['google']);
      await _open(tester, const SecurityPage());
      await _tap(tester, find.widgetWithText(RqButton, 'Unlink'));
      expect(_auth.calls, isEmpty);
      expect(find.text('Add a password first, or you could not sign in.'), findsOneWidget);
      await _quiet(tester);
    });

    testWidgets('other devices are signed out after a question', (WidgetTester tester) async {
      await _setUp();
      await _open(tester, const SecurityPage());
      await _tap(tester, find.text('Sign out everywhere else'));
      expect(_auth.calls, isEmpty);
      await _tap(tester, find.text('Sign out'));
      expect(_auth.calls, <String>['others']);
      await _quiet(tester);
    });
  });

  testWidgets('deleting the account needs the typed word', (WidgetTester tester) async {
    await _setUp();
    await _open(tester, const AccountPage());
    await _tap(tester, find.byWidgetPredicate((Widget w) => w is RqButton && w.label == 'Delete account'));
    RqButton button() => tester
        .widget<RqButton>(find.descendant(of: find.byType(DeleteAccountSheet), matching: find.byType(RqButton)).first);
    expect(button().onPressed, isNull);
    await tester.enterText(
        find.descendant(of: find.byType(DeleteAccountSheet), matching: find.byType(TextField)), 'delete');
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });
}
