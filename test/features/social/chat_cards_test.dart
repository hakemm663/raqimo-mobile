import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/features/social/data/models/inbox_models.dart';
import 'package:raqimo/features/social/domain/entities/chat_card.dart';
import 'package:raqimo/features/social/domain/entities/inbox.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_bubble.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_labels.dart';
import 'package:raqimo/features/social/presentation/widgets/chat_skin.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import '../../support/screens.dart';

Map<String, dynamic> _row(String id,
        {String side = 'in',
        String? body,
        String kind = 'text',
        Map<String, dynamic>? payload,
        String status = 'received',
        String? error,
        int second = 0}) =>
    <String, dynamic>{
      'id': id,
      'direction': side,
      'author': side == 'in' ? 'customer' : 'human',
      'kind': kind,
      'status': status,
      'body': body,
      'payload': payload,
      'error': error,
      'created_at': DateTime(2026, 12, 30, 12, 0, second).toUtc().toIso8601String(),
    };

const Map<String, dynamic> _hidden = <String, dynamic>{'card': 'unsupported'};

ChatThread _thread(String platform, List<Map<String, dynamic>> rows) =>
    threadFromJson(<String, dynamic>{'id': 'c', 'platform': platform, 'status': 'open', 'messages': rows});

Map<String, dynamic> _appointment(String status) => <String, dynamic>{
      'card': 'appointment',
      'status': status,
      'start': DateTime(2027, 1, 4, 15).toUtc().toIso8601String(),
      'end': DateTime(2027, 1, 4, 15, 30).toUtc().toIso8601String(),
      'timezone': 'Africa/Cairo',
    };

const String _notApproved = 'Meta has not approved this app: it needs App Review';

Widget _chat(ChatThread t, {required bool dark}) => Scaffold(
      body: Builder(
        builder: (BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: <Widget>[
          for (final ChatMessage m in t.messages)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child:
                  ChatBubble(m, skin: ChatSkin.of(context, t.chat.platform), platform: t.chat.platform, onRetry: () {}),
            ),
        ]),
      ),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    await loadScreenFonts();
  });
  tearDown(() => setNumberLanguage('en'));

  test('a phone number and nothing else', () {
    expect(phoneIn('01012345678'), '201012345678');
    expect(phoneIn('٠١٠١٢٣٤٥٦٧٨'), '201012345678');
    expect(phoneIn('+20 101 234 5678'), '201012345678');
    expect(phoneIn('+971 50 123 4567'), '971501234567');
    expect(phoneIn('my number is 01012345678'), isNull);
    expect(phoneIn('01312345678'), isNull);
    expect(phoneIn('1234567890'), isNull, reason: 'could be an order number');
    expect(phoneIn(null), isNull);
  });

  test('cards come from the server payload', () {
    final ChatThread t = _thread('messenger', <Map<String, dynamic>>[
      _row('a', body: 'x', payload: _appointment('requested')),
      _row('b', body: 'x', payload: _hidden),
      _row('c', kind: 'other'),
      _row('d', body: 'This message was unsent.\n..', payload: <String, dynamic>{'card': 'unsent'}),
      _row('e', body: 'hello'),
      _row('f', body: 'x', payload: _appointment('something new')),
    ]);
    expect(t.messages.map((ChatMessage m) => m.card.runtimeType),
        <Type>[AppointmentCard, HiddenCard, Null, UnsentCard, Null, Null]);
    expect((t.messages.first.card! as AppointmentCard).start, DateTime(2027, 1, 4, 15));
    ChatCard? old(String platform) =>
        _thread(platform, <Map<String, dynamic>>[_row('c', kind: 'other')]).messages.single.card;
    expect(old('instagram'), isA<HiddenCard>());
    expect(old('whatsapp'), isNull);
  });

  test('the hidden twin of a phone number is left out, a real card stays', () {
    List<String> ids(List<Map<String, dynamic>> rows) =>
        _thread('instagram', rows).messages.map((ChatMessage m) => m.id).toList();
    final Map<String, dynamic> phone = _row('p', body: '01012345678');
    expect(ids(<Map<String, dynamic>>[phone, _row('h', payload: _hidden, second: 3)]), <String>['p']);
    expect(ids(<Map<String, dynamic>>[phone, _row('h', payload: _hidden, second: 40)]), <String>['p', 'h']);
    expect(ids(<Map<String, dynamic>>[phone, _row('h', side: 'out', payload: _hidden, second: 3)]), <String>['p', 'h']);
    expect(
        ids(<Map<String, dynamic>>[_row('p', body: 'hi'), _row('h', payload: _hidden, second: 3)]), <String>['p', 'h']);
  });

  test('the list names a card in the language of the phone', () {
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
    expect(previewLabel(ar, '📅 Appointment request · طلب موعد\n4 Jan'), 'طلب موعد');
    expect(previewLabel(ar, '📅 Appointment confirmed · تم تأكيد الموعد\n4 Jan'), 'تم تأكيد الموعد');
  });

  final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[
    _row('a', body: 'x', payload: _appointment('requested')),
    _row('b', body: 'x', payload: _hidden, second: 1),
    _row('p', body: '01012345678', second: 2),
    _row('u', body: 'This message was unsent.\n..', payload: <String, dynamic>{'card': 'unsent'}, second: 3),
    _row('f', side: 'out', body: 'We are open until 9', status: 'failed', error: _notApproved, second: 4),
    _row('g', side: 'out', body: 'Second reply', status: 'failed', error: 'Number not found', second: 5),
  ];

  testWidgets('the cards, the phone buttons and a reply Meta blocks', (WidgetTester tester) async {
    phone(tester, const Size(390, 1100));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall c) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map<dynamic, dynamic>)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(screen(_chat(_thread('messenger', rows), dark: false)));
    await tester.pumpAndSettle();
    expect(find.text('Appointment request'), findsOneWidget);
    expect(find.textContaining('Jan 4, 2027'), findsOneWidget);
    expect(find.text('Confirm it in Messenger'), findsOneWidget);
    expect(find.text('A card from Messenger'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Message unsent'), findsOneWidget);
    expect(find.textContaining('App Review'), findsNothing, reason: 'the owner can do nothing with that');
    expect(find.textContaining('Your account is fine'), findsOneWidget);
    expect(find.textContaining('Number not found'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget, reason: 'only for the failure that a second try can fix');
    await tester.tap(find.text('Copy the reply and open Messenger'));
    await tester.pump();
    expect(copied, 'We are open until 9');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  for (final (String name, String lang, bool dark, double text) in <(String, String, bool, double)>[
    ('cards_en_dark', 'en', true, 1),
    ('cards_ar_light', 'ar', false, 1),
    ('cards_ar_big', 'ar', false, 1.6),
  ]) {
    testWidgets(name, (WidgetTester tester) async {
      phone(tester, const Size(390, 1300));
      setNumberLanguage(lang);
      await shootFrame(
          tester, name, screen(_chat(_thread('instagram', rows), dark: dark), lang: lang, dark: dark, text: text));
      expect(tester.takeException(), isNull);
      await saveShot(tester, name);
    });
  }
}
