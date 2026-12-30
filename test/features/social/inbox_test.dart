import 'dart:async';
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
import 'package:raqimo/core/state/load_cubit.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/crm/sell_routes.dart';
import 'package:raqimo/features/social/data/models/inbox_models.dart';
import 'package:raqimo/features/social/domain/entities/inbox.dart';
import 'package:raqimo/features/social/domain/repositories/chat_draft_repository.dart';
import 'package:raqimo/features/social/domain/repositories/inbox_repository.dart';
import 'package:raqimo/features/social/presentation/cubit/inbox_cubits.dart';
import 'package:raqimo/features/social/presentation/pages/chat_page.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_bubble.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_composer.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_labels.dart';
import 'package:raqimo/features/social/social_di.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/l10n/app_localizations.dart';

final GlobalKey _shot = GlobalKey();

/// Noon today, so the tests read the same just after midnight.
final DateTime _now = DateUtils.dateOnly(DateTime.now()).add(const Duration(hours: 12));
DateTime _ago({int days = 0, int minutes = 0}) => _now.subtract(Duration(days: days, minutes: minutes));

GoRouter _router(String at) => GoRouter(initialLocation: at, routes: <RouteBase>[
      GoRoute(
          path: '/photo',
          builder: (_, __) => ChatPage(
              chatId: 'mona',
              pick: (_, {required String title, required int maxBytes, required String tooLarge}) async =>
                  (bytes: _dot, contentType: 'image/png', fileName: 'a.png'))),
      ...sellRoutes,
    ]);

/// A one-pixel PNG.
final List<int> _dot = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0x0D, 0x49, 0x48, 0x44, 0x52, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6,
  0, 0, 0, 0x1F, //
  0x15, 0xC4, 0x89, 0, 0, 0, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0, 1, 0, 0, 5, 0, 1, 0x0D, 0x0A, 0x2D,
  0xB4, 0, 0, 0, //
  0, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

Chat _chat(String id, String? name,
        {ChatPlatform on = ChatPlatform.whatsapp,
        bool window = true,
        DateTime? person,
        int unread = 0,
        int? waits,
        bool open = true,
        bool needs = false,
        String? preview,
        String? who}) =>
    Chat(
        id: id,
        platform: on,
        name: name,
        isOpen: open,
        windowOpen: window,
        personUntil: person,
        unread: unread,
        waitingMinutes: waits,
        needsPerson: needs,
        handoffReason: needs ? 'Asks for a discount' : null,
        preview: preview,
        lastAt: _ago(minutes: waits ?? 90),
        windowClosesAt: window ? _now.add(const Duration(hours: 5)) : null,
        customerId: 'c1',
        aiOn: true,
        assigneeId: who,
        channelName: 'Sample Shop');

ChatMessage _m(String id, ChatAuthor by, String? text,
        {MessageStatus? status, DateTime? at, String kind = 'text', String? theirs, String? error, String? media}) =>
    ChatMessage(
        id: id,
        author: by,
        kind: kind,
        text: text,
        at: at ?? _ago(minutes: 30),
        customerReaction: theirs,
        error: error,
        mediaUrl: media,
        status: status ?? (by == ChatAuthor.customer ? MessageStatus.received : MessageStatus.read));

class _Inbox implements InboxRepository {
  InboxSetup setup = (connected: true, aiReady: true, broken: const <String>[]);
  List<Chat> chats = <Chat>[
    _chat('mona', 'Mona Adel', unread: 2, waits: 130, needs: true, preview: 'Is the blue one in stock?', who: 'u'),
    _chat('omar', 'عمر سمير', on: ChatPlatform.instagram, waits: 12, preview: 'بكام التوصيل؟'),
    _chat('late', 'Karim Samir', window: false, preview: 'Thank you'),
    _chat('insta', null,
        on: ChatPlatform.messenger, window: false, person: _now.add(const Duration(days: 3)), preview: null),
  ];
  List<ChatMessage> messages = <ChatMessage>[
    _m('1', ChatAuthor.customer, 'Hello, do you deliver to Maadi?', at: _ago(days: 1, minutes: 60)),
    _m('2', ChatAuthor.team, 'Yes, every day until 9 pm.', at: _ago(days: 1, minutes: 50), theirs: '👍'),
    _m('3', ChatAuthor.customer, 'تمام، اللون الأزرق متوفر؟'),
    _m('4', ChatAuthor.customer, null, kind: 'audio', media: 'https://example.test/a.ogg'),
    _m('5', ChatAuthor.team, 'Let me check',
        status: MessageStatus.failed, error: 'Number not on WhatsApp', at: _ago(minutes: 20)),
    _m('6', ChatAuthor.ai, 'Yes, the blue one is in stock. Shall I keep one for you?',
        status: MessageStatus.suggestion, at: _ago(minutes: 10)),
  ];
  final List<String> calls = <String>[];
  final List<String> keys = <String>[];
  Failure? fails;
  final StreamController<void> live = StreamController<void>.broadcast();

  Future<Either<Failure, Unit>> _log(String call) async {
    if (fails case final Failure f) return left(f);
    calls.add(call);
    return right(unit);
  }

  @override
  Future<Either<Failure, InboxSetup>> getSetup() async => right(setup);
  @override
  Future<Either<Failure, List<Chat>>> getChats(ChatFilter filter,
      {ChatPlatform? platform, String? search, required int max}) async {
    if (fails case final Failure f) return left(f);
    calls.add('list ${filter.name} ${platform?.name ?? '-'} $search');
    return right(chats);
  }

  @override
  Future<Either<Failure, Map<String, String>>> getPhotos(List<String> ids) async {
    calls.add('photos ${ids.join(',')}');
    return right(<String, String>{'omar': 'https://example.test/o.jpg'});
  }

  @override
  Future<Either<Failure, ChatThread>> getThread(String id, {DateTime? before}) async {
    if (before != null && fails != null) return left(fails!);
    final List<ChatMessage> all = <ChatMessage>[
      for (final ChatMessage m in messages)
        if (before == null || m.at.isBefore(before)) m,
    ];
    final List<ChatMessage> page = all.skip(all.length > 200 ? all.length - 200 : 0).toList();
    return right((
      chat: chats.firstWhere((Chat c) => c.id == id),
      messages: page,
      hasMore: all.length > 200,
      oldest: page.firstOrNull?.at,
    ));
  }

  @override
  Future<Either<Failure, Unit>> markRead(String id) {
    chats = <Chat>[
      for (final Chat c in chats)
        c.id == id ? _chat(id, c.name, waits: c.waitingMinutes, needs: c.needsPerson, who: c.assigneeId) : c
    ];
    return _log('read $id');
  }

  @override
  Future<Either<Failure, Unit>> sendText(String id, String text, {required String key}) {
    keys.add(key);
    return _log('send $id $text');
  }

  @override
  Future<Either<Failure, Unit>> sendPhoto(String id, ChatPhoto p, {String? caption, required String key}) {
    keys.add(key);
    return _log('photo $id ${p.contentType} $caption');
  }

  @override
  Future<Either<Failure, Unit>> sendProducts(String id, List<String> products, {String? text, required String key}) =>
      _log('products $id $products $text');
  @override
  Future<Either<Failure, List<ChatOrder>>> getOrders(String id) async => right(const <ChatOrder>[]);
  @override
  Future<Either<Failure, Unit>> sendOrder(String id, String order, {required String key}) => _log('order $id $order');
  @override
  Future<Either<Failure, Unit>> sendTemplate(String id, ChatTemplate t, List<String> v) =>
      _log('template $id ${t.name} $v');
  @override
  Future<Either<Failure, Unit>> sendSuggestion(String id, {String? text}) => _log('approve $id $text');
  @override
  Future<Either<Failure, Unit>> react(String id, String? emoji) => _log('react $id $emoji');
  @override
  Future<Either<Failure, bool>> suggest(String id) async {
    calls.add('suggest $id');
    return right(true);
  }

  @override
  Future<Either<Failure, Unit>> dropSuggestion(String id) => _log('drop $id');
  @override
  Future<Either<Failure, Unit>> hideMessage(String id) => _log('hide $id');
  @override
  Future<Either<Failure, Unit>> setOpen(String id, {required bool open}) => _log('open $id $open');
  @override
  Future<Either<Failure, Unit>> setAiPaused(String id, {required bool paused}) => _log('pause $id $paused');
  @override
  Future<Either<Failure, Unit>> assign(String id, String? userId) => _log('assign $id $userId');
  @override
  Future<Either<Failure, List<SavedReply>>> getSavedReplies() async =>
      right(const <SavedReply>[(id: 'q', shortcut: 'hours', text: 'We are open from 9 to 9.')]);
  @override
  Future<Either<Failure, List<ChatTemplate>>> getTemplates(String id) async => right(const <ChatTemplate>[
        ChatTemplate(name: 'order_ready', language: 'en', body: 'Hi {{1}}, your order {{2}} is ready.', blanks: 2),
      ]);
  @override
  Stream<void> watch() => live.stream;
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
  WorkRole role = WorkRole.sales;
  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(WorkspaceAccess(
      role: role, businessName: 'Sample', modules: const <String>{'crm'}, writable: const <String>{'crm'}));
  @override
  Future<Either<Failure, List<TeamMember>>> team() async => right(const <TeamMember>[
        TeamMember(userId: 'u', role: WorkRole.sales, name: 'Sara Nabil'),
        TeamMember(userId: 'd', role: WorkRole.courier, name: 'Hany Driver'),
      ]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

Future<void> _pump(WidgetTester tester, String at,
    {ThemeMode mode = ThemeMode.dark, String lang = 'en', double text = 1, GoRouter? router}) async {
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
      routerConfig: router ?? _router(at),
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
  late _Workspace workspace;
  setUpAll(_loadFonts);
  setUp(() async {
    await g.reset();
    inbox = _Inbox();
    workspace = _Workspace();
    g
      ..registerSingleton<InboxRepository>(inbox)
      ..registerSingleton<ChatDraftRepository>(_Drafts())
      ..registerSingleton<BusinessContextCubit>(_Business())
      ..registerSingleton(GetTeam(workspace))
      ..registerSingleton(GetWorkspaceAccess(workspace));
    registerInboxUseCases(g);
  });
  tearDownAll(g.reset);

  Finder t(String s) => find.textContaining(s);
  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  String typed(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  group('rules', () {
    test('what may be sent follows the platform and the server', () {
      expect(_chat('a', 'A').rule(_now), ReplyRule.open);
      expect(_chat('a', 'A', window: false).rule(_now), ReplyRule.templateOnly);
      expect(
          _chat('a', 'A', on: ChatPlatform.instagram, window: false, person: _now.add(const Duration(hours: 1)))
              .rule(_now),
          ReplyRule.personOnly);
      expect(_chat('a', 'A', on: ChatPlatform.messenger, window: false, person: _ago(minutes: 1)).rule(_now),
          ReplyRule.closed);
    });

    test('server rows and queries', () {
      final Chat c = chatFromJson(<String, dynamic>{
        'id': 'x',
        'platform': 'instagram',
        'display_name': null,
        'status': 'open',
        'unread_count': 3,
        'window_open': false,
        'human_agent_until': '2030-01-01T00:00:00Z',
        'waiting_minutes': 7,
        'ai_paused': true,
        'ai_summary': <String, dynamic>{'handoff': true, 'reason': 'Price'},
        'channel': <String, dynamic>{'name': 'Shop', 'ai_mode': 'suggest'},
        'customer': <String, dynamic>{'name': 'Mona'},
      });
      expect((c.name, c.unread, c.waitingMinutes, c.needsPerson, c.aiOn, c.aiPaused), ('Mona', 3, 7, true, true, true));
      Map<String, dynamic> row(String status, {String by = 'agent'}) => <String, dynamic>{
            'id': 'm',
            'direction': 'out',
            'author': by,
            'status': status,
            'created_at': '2026-12-01T10:00:00Z'
          };
      expect(messageFromJson(row('discarded')), isNull);
      expect(messageFromJson(row('pending_approval', by: 'ai'))!.status, MessageStatus.suggestion);
      expect(chatQuery(ChatFilter.done, null, ' '), <String, String?>{'status': 'closed'});
      expect(chatQuery(ChatFilter.waiting, ChatPlatform.whatsapp, 'mo'), <String, String?>{
        'status': 'open',
        'waiting': 'true',
        'sort': 'waiting',
        'platform': 'whatsapp',
        'search': 'mo'
      });
    });
  });

  test('a message without text is named in both languages (#51)', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
    expect(previewLabel(en, '[image]'), 'Photo');
    expect(previewLabel(ar, '[audio]'), 'رسالة صوتية');
    for (final String kind in <String>['video', 'document', 'sticker', 'location', 'other', 'template']) {
      expect(previewLabel(ar, '[$kind]'), isNot(contains('[')));
    }
    expect(previewLabel(en, 'Is [it] in stock?'), 'Is [it] in stock?');
  });

  group('the list', () {
    testWidgets('who waits, who needs a person, and the filters', (WidgetTester tester) async {
      await _pump(tester, '/messages');
      expect(t('2 customers are waiting'), findsOneWidget);
      expect(t('The longest: 2 h'), findsOneWidget);
      expect(t('Needs a person'), findsOneWidget);
      expect(t('Unknown customer'), findsOneWidget);
      await _save(tester, 'chat_list_dark');
      await tap(tester, t('2 customers are waiting'));
      expect(inbox.calls, contains('list waiting - '));
      expect(inbox.calls.where((String c) => c.startsWith('photos')), <String>['photos omar,insta']);
      await tap(tester, find.byTooltip('Instagram'));
      expect(inbox.calls.last, 'list waiting instagram ');
      await tester.enterText(find.byType(EditableText), 'mona');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(inbox.calls.last, 'list waiting instagram mona');
    });

    testWidgets('no channel yet, and a failure with a way back', (WidgetTester tester) async {
      inbox.setup = (connected: false, aiReady: false, broken: const <String>[]);
      await _pump(tester, '/messages');
      expect(t('No channel connected yet'), findsOneWidget);
      expect(find.byType(RqChip), findsNothing);
      inbox
        ..setup = (connected: true, aiReady: false, broken: const <String>['Shop page'])
        ..fails = const NetworkFailure();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, '/messages');
      expect(find.byType(RqErrorState), findsOneWidget);
      inbox.fails = null;
      await tap(tester, find.text('Retry'));
      expect(t('Shop page'), findsOneWidget);
    });

    testWidgets('a live change reloads it once', (WidgetTester tester) async {
      await _pump(tester, '/messages');
      final int before = inbox.calls.length;
      inbox.live
        ..add(null)
        ..add(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(inbox.calls.length, before + 1);
    });

    for (final (String lang, ThemeMode mode, double text, String name) in <(String, ThemeMode, double, String)>[
      ('ar', ThemeMode.light, 1, 'chat_list_ar'),
      ('en', ThemeMode.light, 1.5, 'chat_list_large'),
    ]) {
      testWidgets(name, (WidgetTester tester) async {
        await _pump(tester, '/messages', lang: lang, mode: mode, text: text);
        await _save(tester, name);
      });
    }
  });

  testWidgets('the list is quiet under a chat and fresh on return', (WidgetTester tester) async {
    int lists() => inbox.calls.where((String c) => c.startsWith('list')).length;
    await _pump(tester, '/messages');
    await tap(tester, t('Mona Adel'));
    final int before = lists();
    inbox.live.add(null);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(lists(), before);
    tester.element(find.byType(ChatBubble).first).pop();
    await tester.pumpAndSettle();
    expect(lists(), greaterThan(before));
    expect(find.bySemanticsLabel('2 unread'), findsNothing);
  });

  group('a chat', () {
    testWidgets('opens from the list, is read, and answers', (WidgetTester tester) async {
      await _pump(tester, '/messages');
      await tap(tester, t('Mona Adel'));
      expect(inbox.calls, contains('read mona'));
      expect(t('Not sent: '), findsOneWidget);
      expect(t('AI suggestion, not sent'), findsOneWidget);
      await _save(tester, 'chat_dark');
      await tester.scrollUntilVisible(t('Yesterday'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '  On its way ');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(inbox.calls, contains('send mona On its way'));
      expect(typed(tester), isEmpty);
    });

    testWidgets('what is half written is there again, and gone once it is sent', (WidgetTester tester) async {
      await _pump(tester, '/messages/mona');
      await tester.enterText(find.byType(EditableText), 'I will ask');
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, '/messages/omar');
      expect(typed(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, '/messages/mona');
      expect(typed(tester), 'I will ask');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      expect(await g<ChatDraftRepository>().read('mona'), isNull);
    });

    testWidgets('an answer written in the notification is sent once', (WidgetTester tester) async {
      final GoRouter router = _router('/messages');
      await _pump(tester, '/messages', router: router);
      unawaited(router.push('/messages/mona', extra: 'On its way'));
      await tester.pumpAndSettle();
      expect(inbox.calls.where((String c) => c.startsWith('send ')), <String>['send mona On its way']);
      // The day is over: it is said, and the words are still there.
      router.pop();
      await tester.pumpAndSettle();
      unawaited(router.push('/messages/late', extra: 'Sorry'));
      await tester.pumpAndSettle();
      expect(t('Your answer was not sent'), findsOneWidget);
      expect(inbox.calls.where((String c) => c.startsWith('send ')), hasLength(1));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a dropped line keeps the text, and the second try is the same message', (WidgetTester tester) async {
      await _pump(tester, '/messages/mona');
      inbox.fails = const NetworkFailure();
      await tester.enterText(find.byType(EditableText), 'Hello');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(t('the customer gets it once'), findsOneWidget);
      expect(typed(tester), 'Hello');
      await tester.pumpAndSettle(const Duration(seconds: 5));
      inbox.fails = null;
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(typed(tester), isEmpty);
      // The same words later are a new message.
      await tester.enterText(find.byType(EditableText), 'Hello');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(inbox.keys, hasLength(3));
      expect(inbox.keys[1], inbox.keys[0]);
      expect(inbox.keys[2], isNot(inbox.keys[0]));
    });

    testWidgets('a photo is tried again with the same key', (WidgetTester tester) async {
      await _pump(tester, '/photo');
      await tap(tester, find.byTooltip('Add to the message'));
      await tap(tester, find.widgetWithText(RqListRow, 'Photo'));
      inbox.fails = const NetworkFailure();
      await tap(tester, find.widgetWithText(RqButton, 'Send').last);
      expect(t('The photo is not sent yet'), findsOneWidget);
      inbox.fails = null;
      await tap(tester, find.text('Retry').last);
      expect(inbox.calls.last, startsWith('photo mona'));
      expect(inbox.keys, hasLength(2));
      expect(inbox.keys.toSet(), hasLength(1));
    });

    testWidgets('500 messages: opens on the last one, older pages come without a jump', (WidgetTester tester) async {
      inbox.messages = <ChatMessage>[
        for (int i = 1; i <= 500; i++) _m('$i', ChatAuthor.customer, 'Message $i', at: _ago(minutes: 1000 - i)),
      ];
      await _pump(tester, '/messages/mona');
      expect(t('Message 500'), findsOneWidget);
      final ThreadCubit cubit = tester.element(find.byType(ChatComposer)).read<ThreadCubit>();
      List<ChatMessage> shown() => (cubit.state as LoadDone<ThreadView>).data.messages;
      expect(shown(), hasLength(200));

      final ScrollableState list = tester.state(find.byType(Scrollable).first);
      list.position.jumpTo(list.position.maxScrollExtent - 700);
      await tester.pump();
      final String seen = tester.widget<ChatBubble>(find.byType(ChatBubble).last).message.id;
      final double y = tester.getTopLeft(find.byKey(ValueKey<String>(seen))).dy;
      await tester.pump(const Duration(milliseconds: 100));
      expect(shown(), hasLength(400));
      expect(tester.getTopLeft(find.byKey(ValueKey<String>(seen))).dy, y);

      // A new message arrives: nothing that was read is lost or doubled.
      inbox.messages.add(_m('501', ChatAuthor.customer, 'Message 501', at: _ago(minutes: 1)));
      await cubit.load(quiet: true);
      expect(shown().map((ChatMessage m) => m.id), <String>[for (int i = 101; i <= 501; i++) '$i']);

      // Offline the page says so and can be asked again.
      inbox.fails = const NetworkFailure();
      await cubit.loadOlder();
      expect((cubit.state as LoadDone<ThreadView>).data.older, OlderMessages.failed);
      inbox.fails = null;
      await cubit.loadOlder();
      expect(shown(), hasLength(501));
      expect((cubit.state as LoadDone<ThreadView>).data.older, OlderMessages.none);
    });

    testWidgets('the AI suggestion: send, edit, discard', (WidgetTester tester) async {
      await _pump(tester, '/messages/mona');
      await tap(tester, find.widgetWithText(RqButton, 'Send'));
      expect(inbox.calls.last, 'approve 6 null');
      await tap(tester, find.widgetWithText(RqButton, 'Edit'));
      expect(typed(tester), startsWith('Yes, the blue one'));
      await tester.enterText(find.byType(EditableText), 'Yes, it is.');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(inbox.calls.last, 'approve 6 Yes, it is.');
      await tap(tester, find.widgetWithText(RqButton, 'Discard'));
      expect(inbox.calls.last, 'drop 6');
    });

    testWidgets('saved reply goes into the text, AI asks for a person', (WidgetTester tester) async {
      await _pump(tester, '/messages/mona');
      await tap(tester, find.byTooltip('Add to the message'));
      await _save(tester, 'chat_add');
      await tap(tester, t('Saved replies'));
      await tap(tester, t('hours'));
      expect(typed(tester), 'We are open from 9 to 9.');
      expect(inbox.calls.where((String c) => c.startsWith('send')), isEmpty);
      await tap(tester, find.byTooltip('Add to the message'));
      await tester.tap(t('Suggest a reply'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 400));
      expect(inbox.calls, contains('suggest mona'));
      expect(t('a person should answer'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('a photo is shown before it is sent', (WidgetTester tester) async {
      await _pump(tester, '/photo');
      await tap(tester, find.byTooltip('Add to the message'));
      await tap(tester, find.widgetWithText(RqListRow, 'Photo'));
      expect(t('Send this photo?'), findsOneWidget);
      expect(inbox.calls.where((String c) => c.startsWith('photo')), isEmpty);
      await tester.enterText(find.byType(EditableText).last, 'The blue one');
      await tap(tester, find.widgetWithText(RqButton, 'Send').last);
      expect(inbox.calls.last, 'photo mona image/png The blue one');
    });

    testWidgets('WhatsApp after a day: only a filled-in template', (WidgetTester tester) async {
      await _pump(tester, '/messages/late');
      expect(find.byType(ChatComposer), findsNothing);
      await tap(tester, find.widgetWithText(RqButton, 'Send a template'));
      await tap(tester, t('order ready'));
      expect(tester.widget<RqButton>(find.widgetWithText(RqButton, 'Send').last).onPressed, isNull);
      await tester.enterText(find.byType(EditableText).first, 'Karim');
      await tester.enterText(find.byType(EditableText).last, '12');
      await tester.pumpAndSettle();
      expect(t('Hi Karim, your order 12 is ready.'), findsOneWidget);
      await _save(tester, 'chat_template');
      await tap(tester, find.widgetWithText(RqButton, 'Send').last);
      expect(inbox.calls.last, 'template late order_ready [Karim, 12]');
    });

    testWidgets('Messenger after a day still lets a person answer', (WidgetTester tester) async {
      await _pump(tester, '/messages/insta');
      expect(find.byType(ChatComposer), findsOneWidget);
      expect(t('You can still reply yourself until'), findsOneWidget);
    });

    testWidgets('an old suggestion can no longer be sent', (WidgetTester tester) async {
      inbox.messages = <ChatMessage>[...inbox.messages, _m('7', ChatAuthor.customer, 'Never mind')];
      await _pump(tester, '/messages/mona');
      expect(t('An older AI suggestion'), findsOneWidget);
      expect(find.widgetWithText(RqButton, 'Send'), findsNothing);
    });

    testWidgets('Instagram: a double tap likes, Seen is under the last message', (WidgetTester tester) async {
      inbox.messages = <ChatMessage>[
        _m('1', ChatAuthor.customer, 'Is it new?'),
        _m('2', ChatAuthor.customer, 'And how much?'),
        _m('3', ChatAuthor.ai, 'It is new, 450 EGP.', at: _ago(minutes: 29)),
        _m('4', ChatAuthor.team, 'We deliver today', at: _ago(minutes: 28)),
      ];
      await _pump(tester, '/messages/omar');
      expect(find.text('Seen'), findsOneWidget);
      await _save(tester, 'chat_instagram');
      await tester.tap(t('And how much?'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(t('And how much?'));
      await tester.pumpAndSettle();
      expect(inbox.calls.last, 'react 2 ❤️');
    });

    testWidgets('react to their message, remove one only after a yes', (WidgetTester tester) async {
      await _pump(tester, '/messages/mona');
      await tester.longPress(t('الأزرق'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('❤️'));
      expect(inbox.calls.last, 'react 3 ❤️');
      await tester.longPress(t('Let me check'));
      await tester.pumpAndSettle();
      expect(find.text('❤️'), findsNothing);
      await tap(tester, t('Remove from Raqimo'));
      expect(inbox.calls.last, isNot('hide 5'));
      await tap(tester, find.text('Remove'));
      expect(inbox.calls.last, 'hide 5');
    });

    testWidgets('options: who answers, AI, done', (WidgetTester tester) async {
      await _pump(tester, '/messages');
      await tap(tester, t('Mona Adel'));
      Future<void> option(String s) async {
        await tap(tester, find.byTooltip('Chat options'));
        await tap(tester, t(s));
      }

      await tap(tester, find.byTooltip('Chat options'));
      expect(t('Sara Nabil'), findsOneWidget);
      await _save(tester, 'chat_options');
      await tap(tester, t('Who answers'));
      expect(t('Hany Driver'), findsNothing);
      await tap(tester, t('No one yet'));
      expect(inbox.calls.last, 'assign mona null');
      await option('AI replies in this chat');
      expect(inbox.calls.last, 'pause mona true');
      await option('Mark as done');
      expect(inbox.calls, contains('open mona false'));
      expect(find.byType(ChatBubble), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('someone who only looks cannot answer or mark it read', (WidgetTester tester) async {
      workspace.role = WorkRole.viewer;
      await _pump(tester, '/messages/mona');
      expect(find.byType(ChatBubble), findsWidgets);
      expect(find.byType(ChatComposer), findsNothing);
      expect(inbox.calls, isNot(contains('read mona')));
      await tap(tester, find.byTooltip('Chat options'));
      expect(t('Mark as done'), findsNothing);
    });

    for (final (String at, String lang, double text, String name) in <(String, String, double, String)>[
      ('mona', 'ar', 1, 'chat_ar'),
      ('mona', 'en', 1.5, 'chat_large'),
      ('late', 'ar', 1.5, 'chat_closed_large'),
      ('insta', 'en', 1, 'chat_messenger'),
    ]) {
      testWidgets(name, (WidgetTester tester) async {
        await _pump(tester, '/messages/$at', lang: lang, mode: ThemeMode.light, text: text);
        await _save(tester, name);
      });
    }
  });
}
