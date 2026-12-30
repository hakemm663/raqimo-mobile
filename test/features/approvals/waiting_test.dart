import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/usecases/usecase.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/confirm_proposal.dart';
import 'package:raqimo/features/ai_chat/domain/usecases/reject_proposal.dart';
import 'package:raqimo/features/approvals/data/waiting_model.dart';
import 'package:raqimo/features/approvals/data/waiting_remote_data_source.dart';
import 'package:raqimo/features/approvals/data/waiting_repository_impl.dart';
import 'package:raqimo/features/approvals/domain/entities/waiting_card.dart';
import 'package:raqimo/features/approvals/domain/usecases/waiting_usecases.dart';
import 'package:raqimo/features/approvals/presentation/cubit/waiting_cubit.dart';
import 'package:raqimo/features/approvals/presentation/pages/waiting_page.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';

import '../../support/screens.dart';

Map<String, dynamic> _sale({String id = 'w1', int minutes = 45, String path = 'order'}) => <String, dynamic>{
      'id': id,
      'source': 'workflow',
      'kind': 'sale',
      'title': <String, String>{'en': 'Sara wants to order', 'ar': 'سارة تريد أن تطلب'},
      'detail': <String, String>{'en': 'In stock: 12', 'ar': 'المتاح: 12'},
      'data': <String, dynamic>{
        'path': path,
        'lines': <Map<String, dynamic>>[
          <String, dynamic>{'name': 'Mug', 'qty': 2, 'unitPrice': 150},
          <String, dynamic>{'name': 'Gift box', 'qty': 1, 'unitPrice': null},
        ],
        'total': 300,
        'currency': 'EGP',
        'address': '12 Nile St',
      },
      'createdAt': DateTime.now().subtract(const Duration(minutes: 15)).toUtc().toIso8601String(),
      'expiresAt': DateTime.now().add(Duration(minutes: minutes, seconds: 30)).toUtc().toIso8601String(),
    };

const Map<String, dynamic> _ai = <String, dynamic>{
  'id': 'a1',
  'source': 'ai',
  'kind': 'set_working_hours',
  'title': <String, String>{'en': 'Raqimo AI needs your OK', 'ar': 'ذكاء رقيمو يحتاج موافقتك'},
  'detail': <String, String>{'en': 'set_working_hours', 'ar': 'set_working_hours'},
  'data': <String, dynamic>{},
  'createdAt': '2026-12-30T10:00:00Z',
  'expiresAt': '2099-01-01T10:00:00Z',
};

final LeaveRequest _leave = LeaveRequest(
    id: 'l1',
    userId: 'u',
    kind: 'annual',
    start: DateTime(2027, 1, 4),
    end: DateTime(2027, 1, 6),
    status: 'pending',
    employeeName: 'Omar');

class _Api extends Fake implements BackendApiClient {
  List<Map<String, dynamic>> items = <Map<String, dynamic>>[_sale(), _ai];
  Object? error;
  Object? answerError;
  Map<String, dynamic> run = <String, dynamic>{
    'outcome': 'order_created',
    'subject_type': 'orders',
    'subject_id': 'o1'
  };
  Completer<void>? hold;
  final List<(String, Object?)> posts = <(String, Object?)>[];

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    if (error case final Object e) throw e;
    return <String, dynamic>{'items': items, 'total': items.length};
  }

  @override
  dynamic noSuchMethod(Invocation i) async {
    if (i.memberName != #post) return super.noSuchMethod(i);
    posts.add((i.positionalArguments.first as String, i.namedArguments[#body]));
    await hold?.future;
    if (answerError case final Object e) throw e;
    final String id = (i.positionalArguments.first as String).split('/').last;
    items = <Map<String, dynamic>>[...items.where((Map<String, dynamic> m) => m['id'] != id)];
    return <String, dynamic>{'run': run};
  }
}

class _Pending extends Fake implements GetPendingLeave {
  List<LeaveRequest> requests = <LeaveRequest>[_leave];
  int asked = 0;
  @override
  Future<Either<Failure, List<LeaveRequest>>> call(NoParams _) async {
    asked++;
    return right(requests);
  }
}

class _Decide extends Fake implements DecideLeave {
  final List<({String id, bool approve})> decided = <({String id, bool approve})>[];
  @override
  Future<Either<Failure, Unit>> call(({String id, bool approve}) p) async {
    decided.add(p);
    return right(unit);
  }
}

class _Confirm extends Fake implements ConfirmProposal {
  final List<String> ids = <String>[];
  @override
  Future<Either<Failure, Unit>> call(String id) async {
    ids.add(id);
    return right(unit);
  }
}

class _Reject extends Fake implements RejectProposal {}

typedef _Rig = ({WaitingCubit cubit, _Api api, _Pending leave, _Decide decide, _Confirm confirm});

_Rig _rig() {
  final _Api api = _Api();
  final _Pending leave = _Pending();
  final _Decide decide = _Decide();
  final _Confirm confirm = _Confirm();
  final WaitingRepositoryImpl repo = WaitingRepositoryImpl(WaitingRemoteDataSource(api));
  final WaitingCubit cubit =
      WaitingCubit(GetWaitingCards(repo, leave), AnswerWaitingCard(repo, confirm, _Reject(), decide));
  addTearDown(cubit.close);
  return (cubit: cubit, api: api, leave: leave, decide: decide, confirm: confirm);
}

List<WaitingCard> _cards(WaitingCubit c) => (c.state as WaitingLoaded).cards;

Future<void> _open(WidgetTester tester, WaitingCubit cubit,
    {String lang = 'en',
    bool dark = true,
    double text = 1,
    String? card,
    bool approve = false,
    String name = 'waiting'}) async {
  final GoRouter router = GoRouter(routes: <RouteBase>[
    GoRoute(path: '/', builder: (_, __) => WaitingPage(cardId: card, approve: approve)),
    GoRoute(path: '/orders/:id', builder: (_, GoRouterState s) => Text('order ${s.pathParameters['id']}')),
  ]);
  addTearDown(router.dispose);
  await shootFrame(tester, name,
      BlocProvider<WaitingCubit>.value(value: cubit, child: routedScreen(router, lang: lang, dark: dark, text: text)));
}

void main() {
  setUpAll(loadScreenFonts);

  group('the card', () {
    test('keeps a line without a price apart from a free one', () {
      final WaitingCard c = waitingCardFromJson(_sale());
      expect(c.lines.map((WaitingLine l) => l.unitPrice), <double?>[150, null]);
      expect(c.total, 300);
      expect(c.isQuote, isFalse);
      expect(waitingCardFromJson(_sale(path: 'quote')).isQuote, isTrue);
    });

    test('knows how much of its time is left', () {
      final DateTime t = DateTime(2026, 12, 30, 10);
      WaitingCard at(DateTime? end) => WaitingCard(
          id: 'x',
          source: WaitingSource.workflow,
          kind: 'sale',
          title: waitingCardFromJson(_ai).title,
          detail: waitingCardFromJson(_ai).detail,
          createdAt: t,
          expiresAt: end);
      final WaitingCard hour = at(t.add(const Duration(hours: 1)));
      expect(hour.shareLeft(t.add(const Duration(minutes: 45))), 0.25);
      expect(hour.ended(t.add(const Duration(hours: 1))), isTrue);
      expect(hour.shareLeft(t.add(const Duration(hours: 2))), 0);
      expect(at(null).ended(t.add(const Duration(days: 900))), isFalse);
    });
  });

  group('the list', () {
    test('has leave requests for a manager only, after what has a deadline', () async {
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      expect(_cards(r.cubit).map((WaitingCard c) => c.id), <String>['w1', 'a1', 'l1']);
      expect(r.cubit.count, 3);

      final _Rig staff = _rig();
      await staff.cubit.start(withLeave: false);
      expect(staff.leave.asked, 0);
      expect(staff.cubit.count, 2);
    });

    test('stays when the line drops, and says so when there was none', () async {
      final _Rig r = _rig();
      r.api.error = const BackendApiException(0, 'offline', isNetwork: true);
      await r.cubit.start(withLeave: false);
      expect(r.cubit.state, isA<WaitingFailed>().having((WaitingFailed s) => s.failure, 'why', isA<NetworkFailure>()));
      r.api.error = null;
      await r.cubit.load();
      r.api.error = const BackendApiException(0, 'offline', isNetwork: true);
      await r.cubit.load();
      expect(r.cubit.count, 2);
    });

    test('of the last person is gone after signing out', () async {
      final _Rig r = _rig();
      final Future<void> late = r.cubit.start(withLeave: true);
      r.cubit.reset();
      await late;
      expect(r.cubit.state, isA<WaitingLoading>());
    });
  });

  group('an answer', () {
    test('goes once for two quick taps', () async {
      final _Rig r = _rig();
      await r.cubit.start(withLeave: false);
      final WaitingCard card = _cards(r.cubit).first;
      r.api.hold = Completer<void>();
      final Future<Either<Failure, WaitingAnswer>?> first = r.cubit.answer(card, approve: true);
      expect(await r.cubit.answer(card, approve: true), isNull);
      r.api.hold!.complete();
      expect((await first)!.isRight(), isTrue);
      expect(r.api.posts, hasLength(1));
      expect(_cards(r.cubit).map((WaitingCard c) => c.id), <String>['a1']);
    });

    test('goes to whoever asked', () async {
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      final List<WaitingCard> cards = _cards(r.cubit);
      await r.cubit.answer(cards[0], approve: false, note: '  no stock ');
      await r.cubit.answer(cards[1], approve: true);
      await r.cubit.answer(cards[2], approve: false);
      expect(r.api.posts.single.$1, '/workflows/waiting/w1');
      expect(r.api.posts.single.$2, <String, dynamic>{'approve': false, 'note': 'no stock'});
      expect(r.confirm.ids, <String>['a1']);
      expect(r.decide.decided, <({String id, bool approve})>[(id: 'l1', approve: false)]);
    });

    for (final String code in <String>['approval_answered', 'approval_expired']) {
      test('that comes too late ($code) takes the card away and says why', () async {
        final _Rig r = _rig();
        await r.cubit.start(withLeave: false);
        r.api.answerError = BackendApiException(409, 'x', code: code);
        r.api.items = <Map<String, dynamic>>[_ai];
        final Either<Failure, WaitingAnswer>? a = await r.cubit.answer(_cards(r.cubit).first, approve: true);
        expect((a!.getLeft().toNullable()! as ServerFailure).code, code);
        expect(_cards(r.cubit).map((WaitingCard c) => c.id), <String>['a1']);
      });
    }

    test('that did not get through leaves the card', () async {
      final _Rig r = _rig();
      await r.cubit.start(withLeave: false);
      r.api.answerError = const BackendApiException(0, 'offline', isNetwork: true);
      await r.cubit.answer(_cards(r.cubit).first, approve: true);
      final WaitingLoaded s = r.cubit.state as WaitingLoaded;
      expect(s.cards, hasLength(2));
      expect(s.answering, isEmpty);
    });
  });

  group('the page', () {
    testWidgets('a yes to a chat order opens the order that was made', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      await _open(tester, r.cubit, name: 'waiting_en_dark');
      expect(find.text('Needs a price'), findsOneWidget);
      expect(find.text('set_working_hours'), findsNothing);
      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();
      expect(find.text('order o1'), findsOneWidget);
    });

    testWidgets('yes in the notification answers that one card, once', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      await _open(tester, r.cubit, card: 'l1', approve: true);
      await tester.pumpAndSettle();
      expect(r.decide.decided, <({String id, bool approve})>[(id: 'l1', approve: true)]);
      expect(r.api.posts, isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('yes in the notification does nothing for a card that is gone', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      await _open(tester, r.cubit, card: 'other', approve: true);
      await tester.pumpAndSettle();
      expect(r.decide.decided, isEmpty);
      expect(r.api.posts, isEmpty);
    });

    testWidgets('a no asks for a reason first', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: false);
      await _open(tester, r.cubit);
      await tester.tap(find.text('Refuse'));
      await tester.pumpAndSettle();
      expect(r.api.posts, isEmpty);
      await tester.enterText(find.byType(EditableText), 'Closed today');
      await tester.tap(find.text('Refuse').last);
      await tester.pumpAndSettle();
      expect(r.api.posts.single.$2, <String, dynamic>{'approve': false, 'note': 'Closed today'});
    });

    testWidgets('says that stock ran out, not "done"', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      r.api.run = <String, dynamic>{'outcome': 'sold_out'};
      await r.cubit.start(withLeave: false);
      await _open(tester, r.cubit);
      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();
      expect(find.textContaining('it was sold'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
    });

    testWidgets('no answer is possible after the time is up', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      r.api.items = <Map<String, dynamic>>[_sale(minutes: -5)];
      await r.cubit.start(withLeave: false);
      await _open(tester, r.cubit);
      expect(find.text('Time is up'), findsOneWidget);
      await tester.tap(find.text('Confirm order'), warnIfMissed: false);
      await tester.pump();
      expect(r.api.posts, isEmpty);
    });

    testWidgets('the card of the notification comes first', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      await _open(tester, r.cubit, card: 'l1');
      expect(tester.getTopLeft(find.textContaining('asks for leave')).dy,
          lessThan(tester.getTopLeft(find.text('Sara wants to order')).dy));
    });

    testWidgets('fits in Arabic, on a small phone, with large text', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      await r.cubit.start(withLeave: true);
      await _open(tester, r.cubit, lang: 'ar', dark: false, name: 'waiting_ar_light');
      expect(find.text('تأكيد الطلب'), findsOneWidget);
      phone(tester, const Size(320, 640));
      await _open(tester, r.cubit, lang: 'ar', text: 1.6);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is calm when nothing waits', (WidgetTester tester) async {
      phone(tester);
      final _Rig r = _rig();
      r.api.items = <Map<String, dynamic>>[];
      await r.cubit.start(withLeave: false);
      await _open(tester, r.cubit, name: 'waiting_empty');
      expect(find.text('You are up to date'), findsOneWidget);
    });
  });
}
