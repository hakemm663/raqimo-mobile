/// Golden / screenshot test for the AI chat and history screens.
///
/// Run with:
///   SCREENS_DIR=/tmp/screens \
///   ICON_FONT=<path-to-MaterialIcons-Regular.otf> \
///   flutter test test/features/ai_chat/ai_chat_golden_test.dart --update-goldens
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_alert.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_ask_result.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_conversation_detail.dart';
import 'package:raqimo/features/ai_chat/domain/entities/agent_step.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_stream_event.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/domain/entities/citation.dart';
import 'package:raqimo/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ask_ai_stream.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/confirm_proposal.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/delete_conversation.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/get_ai_alerts.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/get_conversation.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/get_conversations.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/reject_proposal.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/rename_conversation.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_cubit.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/chat_state.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/history_cubit.dart';
import 'package:raqimo/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_prefs.dart';
import 'package:raqimo/features/ai_chat/domain/repositories/ai_prefs_repository.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/ai_prefs_usecases.dart';
import 'package:raqimo/features/ai_chat/presentation/cubit/ai_prefs_cubit.dart';
import 'package:raqimo/core/di/injection.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/l10n/app_localizations.dart';

// ─────────────────────────── fake repo ──────────────────────────────────────

final DateTime _now = DateTime.now();
AiConversation _c(String id, String title, int days) => AiConversation(
    id: id,
    title: title,
    createdAt: _now,
    updatedAt: DateTime(_now.year, _now.month, _now.day - days));

class _Prefs implements AiPrefsRepository {
  AiPrefs value = const AiPrefs();
  @override
  AiPrefs read() => value;
  @override
  Future<void> save(AiPrefs prefs) async => value = prefs;
}

/// Answers when the test says so, and keeps the saved chats.
class _Repo extends _NullRepo {
  final List<String> asked = <String>[];
  final List<StreamController<AiStreamEvent>> turns = <StreamController<AiStreamEvent>>[];
  List<AiConversation> chats = <AiConversation>[
    _c('c1', 'Overdue invoices', 0),
    _c('c2', 'ما إجمالي المبيعات هذا الشهر؟', 1),
    _c('c3', 'Best selling products', 5),
    _c('c4', 'Office rent', 20),
    _c('c5', 'First plan', 90),
  ];

  @override
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) {
    asked.add('$question|$conversationId|$locale');
    turns.add(StreamController<AiStreamEvent>());
    return turns.last.stream;
  }

  @override
  Future<Either<Failure, List<AiConversation>>> getConversations() async => right(chats);
  @override
  Future<Either<Failure, AiConversationDetail>> getConversation(String id) async => right(AiConversationDetail(
        conversation: chats.firstWhere((AiConversation c) => c.id == id),
        messages: <ChatMessage>[
          ChatMessage(id: 'u', role: ChatRole.user, content: 'Old question', createdAt: _t),
          ChatMessage(
              id: 'a', role: ChatRole.assistant, content: 'Old answer', createdAt: _t, streamStatus: ChatStreamStatus.done),
        ],
      ));
  @override
  Future<Either<Failure, Unit>> renameConversation(String id, String title) async {
    chats = <AiConversation>[for (final AiConversation c in chats) c.id == id ? _c(id, title, 0) : c];
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteConversation(String id) async {
    chats = <AiConversation>[for (final AiConversation c in chats) if (c.id != id) c];
    return right(unit);
  }
}

class _NullRepo implements AiChatRepository {
  @override
  Stream<AiStreamEvent> askStream({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) async* {}

  @override
  Future<Either<Failure, AiAskResult>> ask({
    required String question,
    String? conversationId,
    List<ChatMessage> history = const <ChatMessage>[],
    String locale = 'en',
  }) async =>
      left(const ServerFailure());

  @override
  Future<Either<Failure, Unit>> confirm(String id) async => right(unit);
  @override
  Future<Either<Failure, Unit>> reject(String id) async => right(unit);
  @override
  Future<Either<Failure, List<AiAlert>>> getAlerts() async =>
      right(const <AiAlert>[]);
  @override
  Future<Either<Failure, List<AiConversation>>> getConversations() async =>
      right(const <AiConversation>[]);
  @override
  Future<Either<Failure, AiConversationDetail>> getConversation(
          String id) async =>
      left(const ServerFailure());
  @override
  Future<Either<Failure, Unit>> renameConversation(
          String id, String title) async =>
      right(unit);
  @override
  Future<Either<Failure, Unit>> deleteConversation(String id) async =>
      right(unit);
}

// ─────────────────────────── seedable cubits ─────────────────────────────────

class _SeedCubit extends ChatCubit {
  _SeedCubit(AiChatRepository r)
      : super(
          AskAiStream(r),
          AskAi(r),
          ConfirmProposal(r),
          RejectProposal(r),
          GetAiAlerts(r),
        );

  void seed(ChatLoaded s) => emit(s);
}

// ─────────────────────────── fake data ───────────────────────────────────────

final DateTime _t = DateTime(2026, 12, 25, 10, 0);

/// Scenario 1 — dark EN, stream in progress.
ChatLoaded _stateWorking() => ChatLoaded(
      <ChatMessage>[
        ChatMessage(
          id: 'u1',
          role: ChatRole.user,
          content: "What's my revenue this month?",
          createdAt: _t,
        ),
        ChatMessage(
          id: 'a1',
          role: ChatRole.assistant,
          content: 'Here is a summary of your December revenue so far',
          createdAt: _t,
          streamStatus: ChatStreamStatus.streaming,
          steps: const <AgentStep>[
            AgentStep(
                id: 's1',
                kind: AgentStepKind.read,
                label: 'Fetching revenue data',
                status: AgentStepStatus.done,
                summary: 'Found 23 invoices totalling SAR 42,800'),
            AgentStep(
                id: 's2',
                kind: AgentStepKind.action,
                label: 'Calculating totals',
                status: AgentStepStatus.running),
          ],
        ),
      ],
      sending: true,
      streaming: true,
      streamingTurnId: 'a1',
    );

/// Scenario 2 — dark EN, finished answer with markdown table + action card.
ChatLoaded _stateFinished() => ChatLoaded(
      <ChatMessage>[
        ChatMessage(
          id: 'u1',
          role: ChatRole.user,
          content: "What's my revenue this month?",
          createdAt: _t,
        ),
        ChatMessage(
          id: 'a1',
          role: ChatRole.assistant,
          content: '''
Your revenue for December 2026:

| Category | Amount (SAR) |
|---|---|
| Invoices paid | 38,400 |
| Pending | 4,200 |
| **Total** | **42,600** |

Compared to November you are **up 12 %**. 🟢

Would you like me to record a payment for the SAR 4,200 outstanding?
''',
          createdAt: _t,
          streamStatus: ChatStreamStatus.done,
          citations: const <Citation>[
            Citation(id: 'c1', title: 'Invoices', href: '/invoices'),
            Citation(id: 'c2', title: 'Expenses', href: '/expenses'),
          ],
          suggestions: const <String>[
            'Show me overdue invoices',
            'Compare with last quarter',
          ],
          proposals: <AiProposal>[
            const AiProposal(
              id: 'pr1',
              kind: ProposalKind.payment,
              summary: 'Record payment of SAR 4,200 from Al-Farsi Trading',
              fields: <String, dynamic>{
                'amount': 4200,
                'currency': 'SAR',
                'client': 'Al-Farsi Trading',
              },
            ),
          ],
        ),
      ],
      sending: false,
      streaming: false,
    );

/// Scenario 3 — light AR, finished answer (Arabic).
ChatLoaded _stateArabic() => ChatLoaded(
      <ChatMessage>[
        ChatMessage(
          id: 'u1',
          role: ChatRole.user,
          content: 'ما هي إيراداتي هذا الشهر؟',
          createdAt: _t,
        ),
        ChatMessage(
          id: 'a1',
          role: ChatRole.assistant,
          content:
              'إيراداتك في ديسمبر 2026 بلغت **42,600 ريال سعودي**، '
              'وهو ما يمثل زيادة بنسبة 12% مقارنةً بشهر نوفمبر. 🟢\n\n'
              'الفواتير المدفوعة: 38,400 ريال\n'
              'الفواتير المعلقة: 4,200 ريال',
          createdAt: _t,
          streamStatus: ChatStreamStatus.done,
          suggestions: const <String>[
            'عرض الفواتير المتأخرة',
            'مقارنة بالربع الماضي',
          ],
        ),
      ],
      sending: false,
      streaming: false,
    );

// ─────────────────────────── helpers ─────────────────────────────────────────

final GlobalKey _shot = GlobalKey();
_Prefs _prefs = _Prefs();

/// The orb never rests, so there is no settling.
///
/// Ending a stream finishes outside the test's own clock, so let real time in.
Future<void> _go(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;

  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(
          File(f).readAsBytes().then((Uint8List b) => ByteData.sublistView(b)));
    }
    return loader.load();
  }

  const List<String> w = <String>['Regular', 'Medium', 'SemiBold', 'Bold'];
  await load(
      'Plus Jakarta Sans',
      w.map((String x) =>
          '${Directory.current.path}/assets/fonts/PlusJakartaSans-$x.ttf'));
  await load('Cairo',
      w.map((String x) => '${Directory.current.path}/assets/fonts/Cairo-$x.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await box.toImage(pixelRatio: 2);
    final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory(dir).createSync(recursive: true);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _pumpChat(
  WidgetTester tester, {
  required ChatLoaded state,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.dark,
  AiChatRepository? repository,
  double textScale = 1,
  bool inTab = false,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(390, 844) * 2
    ..padding = FakeViewPadding(top: 94, bottom: 68)
    ..viewPadding = FakeViewPadding(top: 94, bottom: 68);
  addTearDown(tester.view.reset);

  final AiChatRepository repo = repository ?? _NullRepo();
  await getIt.reset();
  addTearDown(getIt.reset);
  getIt
    ..registerFactory<AiPrefsCubit>(() => AiPrefsCubit(ReadAiPrefs(_prefs), SaveAiPrefs(_prefs)))
    ..registerFactory<HistoryCubit>(() => HistoryCubit(
        GetConversations(repo), GetConversation(repo), RenameConversation(repo), DeleteConversation(repo)));
  final _SeedCubit cubit = _SeedCubit(repo)..seed(state);

  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: inTab
          ? Scaffold(
              extendBody: true,
              body: AiChatPage(cubit: cubit),
              bottomNavigationBar: RqNavBar(
                items: const <RqNavItem>[
                  RqNavItem(icon: Icons.home_outlined, label: 'Home'),
                  RqNavItem(icon: Icons.receipt_long_outlined, label: 'Sales'),
                  RqNavItem(icon: Icons.auto_awesome_outlined, label: 'AI'),
                  RqNavItem(icon: Icons.work_outline_rounded, label: 'Work'),
                  RqNavItem(icon: Icons.grid_view_outlined, label: 'More'),
                ],
                currentIndex: 2,
                onChanged: (_) {},
                onCreate: () {},
              ),
            )
          : AiChatPage(cubit: cubit),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
}

// ─────────────────────────── tests ───────────────────────────────────────────

void main() {
  setUpAll(() async {
    // visibility_detector uses a 500ms debounce timer; collapse it so tests
    // don't leave pending timers on teardown.
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    await _loadFonts();
  });
  setUp(() => _prefs = _Prefs());

  testWidgets('ai_chat dark EN — stream in progress',
      (WidgetTester tester) async {
    await _pumpChat(tester, state: _stateWorking());
    await _save(tester, 'ai_chat_dark_en_working');
  });

  testWidgets('ai_chat dark EN — finished answer with table + proposal card',
      (WidgetTester tester) async {
    await _pumpChat(tester, state: _stateFinished());
    await _save(tester, 'ai_chat_dark_en_finished');
  });

  testWidgets('ai_chat light AR — finished Arabic answer',
      (WidgetTester tester) async {
    await _pumpChat(
      tester,
      state: _stateArabic(),
      locale: const Locale('ar'),
      mode: ThemeMode.light,
    );
    await _save(tester, 'ai_chat_light_ar_answer');
  });

  const ChatLoaded empty = ChatLoaded(<ChatMessage>[]);

  for (final (String lang, ThemeMode mode, double scale, String name) in <(String, ThemeMode, double, String)>[
    ('en', ThemeMode.dark, 1, 'ai_start_dark'),
    ('ar', ThemeMode.light, 1, 'ai_start_ar'),
    ('en', ThemeMode.light, 1.5, 'ai_start_large'),
  ]) {
    testWidgets('a new chat fits: $name', (WidgetTester tester) async {
      await _pumpChat(tester, state: empty, locale: Locale(lang), mode: mode, textScale: scale);
      await _save(tester, name);
      final AppLocalizations l = lookupAppLocalizations(Locale(lang));
      expect(find.byTooltip(l.aiHistoryTitle), findsOneWidget);
      expect(find.byTooltip(l.aiNewChat), findsNothing);
      await tester.tap(find.byTooltip(l.aiTools));
      await _go(tester);
      await _save(tester, '${name}_tools');
      await tester.tap(find.text(l.aiModeAsk));
      await _go(tester);
      expect(_prefs.value.mode, AiMode.ask);
      expect(find.text(l.aiAskOnly), findsOneWidget);
      await tester.tap(find.text(l.aiModelAuto));
      await _go(tester);
      await _save(tester, '${name}_models');
      await tester.tap(find.text('Raqimo Pro'));
      await _go(tester);
      await tester.tap(find.text(l.aiEffortHigh));
      await _go(tester);
      expect((_prefs.value.model, _prefs.value.effort, _prefs.value.mode), (AiModel.pro, AiEffort.high, AiMode.ask));
    });
  }

  testWidgets('as a tab: the input stays above the bar, and right above the keyboard', (WidgetTester tester) async {
    await _pumpChat(tester, state: _stateFinished(), inTab: true);
    await _go(tester);
    final Finder send = find.byTooltip('Send');
    expect(tester.getBottomLeft(send).dy, lessThan(tester.getTopLeft(find.byType(RqNavBar)).dy));
    await _save(tester, 'ai_tab');
    tester.view
      ..viewInsets = const FakeViewPadding(bottom: 672)
      ..padding = const FakeViewPadding(top: 94);
    await _go(tester);
    final double gap = 844 - 336 - tester.getBottomLeft(send).dy;
    expect(gap, inInclusiveRange(0, 30));
    await _save(tester, 'ai_tab_keyboard');
  });

  testWidgets('a quick prompt is written, not sent', (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pumpChat(tester, state: empty, repository: repo);
    await tester.tap(find.byTooltip('Mode and quick prompts'));
    await _go(tester);
    await tester.tap(find.text('Prepare an invoice for…'));
    await _go(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Prepare an invoice for ');
    expect(repo.asked, isEmpty);
  });

  testWidgets('a question typed during an answer waits for its turn; a new chat clears it',
      (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pumpChat(tester, state: empty, repository: repo);
    Future<void> ask(String q) async {
      await tester.enterText(find.byType(TextField), q);
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await _go(tester);
    }

    await ask('First');
    expect(find.byTooltip('New chat'), findsOneWidget);
    await ask('Second');
    expect(repo.asked, <String>['First|null|en']);
    expect(find.text('Waiting: Second'), findsOneWidget);
    repo.turns.first
      ..add(AiStreamAnswerDeltaEvent('Done one'))
      ..add(AiStreamDoneEvent(conversationId: 'c1'));
    await _go(tester);
    expect(repo.asked.last, 'Second|c1|en');
    expect(find.text('Waiting: Second'), findsNothing);
    await tester.tap(find.byTooltip('New chat'));
    await _go(tester);
    expect(find.byTooltip('New chat'), findsNothing);
    await ask('Third');
    expect(repo.asked.last, 'Third|null|en');
    await tester.tap(find.byTooltip('New chat'));
    await _go(tester);
  });

  testWidgets('reading aloud starts and stops only from its button', (WidgetTester tester) async {
    final List<String> voice = <String>[];
    const MethodChannel tts = MethodChannel('flutter_tts');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(tts, (MethodCall c) async {
      voice.add(c.method);
      return 1;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(tts, null));
    final _Repo repo = _Repo();
    await _pumpChat(tester, state: empty, repository: repo);
    await tester.enterText(find.byType(TextField), 'Hello there');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await _go(tester);
    repo.turns.first
      ..add(AiStreamAnswerDeltaEvent('All good'))
      ..add(AiStreamDoneEvent(conversationId: 'c1'));
    await _go(tester);
    expect(voice, isEmpty);
    await tester.tap(find.byTooltip('Read aloud'));
    await _go(tester);
    expect(voice, contains('speak'));
    await tester.tap(find.byTooltip('Stop reading'));
    await _go(tester);
    expect(voice.last, 'stop');
    expect(find.byTooltip('Read aloud'), findsOneWidget);
  });

  testWidgets('a finished answer stays finished when the connection stays open', (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pumpChat(tester, state: empty, repository: repo);
    await tester.enterText(find.byType(TextField), 'Hello there');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await _go(tester);
    repo.turns.first
      ..add(AiStreamAnswerDeltaEvent('All good'))
      ..add(AiStreamDoneEvent(conversationId: 'c1'));
    await _go(tester);
    await tester.pump(const Duration(seconds: 61));
    expect(find.byTooltip('Read aloud'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (String lang, ThemeMode mode, double scale, String name) in <(String, ThemeMode, double, String)>[
    ('en', ThemeMode.dark, 1, 'ai_history_dark'),
    ('ar', ThemeMode.light, 1, 'ai_history_ar'),
    ('en', ThemeMode.light, 1.5, 'ai_history_large'),
  ]) {
    testWidgets('history over the chat: $name', (WidgetTester tester) async {
      await _pumpChat(tester,
          state: _stateFinished(), repository: _Repo(), locale: Locale(lang), mode: mode, textScale: scale);
      final AppLocalizations l = lookupAppLocalizations(Locale(lang));
      await tester.tap(find.byTooltip(l.aiHistoryTitle));
      await _go(tester);
      expect(find.text(l.aiHistory7), findsOneWidget);
      expect(find.text(l.aiHistory30), findsOneWidget);
      await _save(tester, name);
    });
  }

  testWidgets('history: open, rename, delete the open chat', (WidgetTester tester) async {
    final _Repo repo = _Repo();
    await _pumpChat(tester, state: empty, repository: repo);
    Future<void> history() async {
      await tester.tap(find.byTooltip('Conversations').evaluate().isEmpty
          ? find.byIcon(Icons.history_rounded)
          : find.byTooltip('Conversations'));
      await _go(tester);
    }

    await history();
    await tester.tap(find.text('Overdue invoices'));
    await _go(tester);
    expect(find.text('Old question'), findsOneWidget);
    await history();
    await tester.tap(find.byTooltip('Chat options').first);
    await _go(tester);
    await tester.tap(find.text('Rename'));
    await _go(tester);
    await tester.enterText(find.byType(TextField).last, 'Late payers');
    await tester.tap(find.widgetWithText(RqButton, 'Save'));
    await _go(tester);
    expect(find.text('Late payers'), findsOneWidget);
    await tester.tap(find.byTooltip('Chat options').first);
    await _go(tester);
    await tester.tap(find.text('Delete'));
    await _go(tester);
    await tester.tap(find.text('Delete').last);
    await _go(tester);
    expect(find.text('Late payers'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await _go(tester);
    expect(find.text('Old question'), findsNothing);
  });
}
