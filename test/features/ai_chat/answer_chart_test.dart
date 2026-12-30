import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/utils/money_formatter.dart';
import 'package:raqimo/core/utils/xlsx.dart';
import 'package:raqimo/features/ai_chat/data/models/chat_message_model.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_stream_event.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/presentation/services/ai_tts_service.dart';
import 'package:raqimo/features/ai_chat/presentation/widgets/answer_chart_card.dart';
import 'package:raqimo/features/ai_chat/presentation/widgets/chart_file_sheet.dart';
import 'package:raqimo/features/ai_chat/presentation/widgets/chart_pdf.dart';
import 'package:raqimo/features/ai_chat/presentation/widgets/chat_bubble.dart';
import 'package:raqimo/l10n/app_localizations.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../support/screens.dart';

class _Business extends Cubit<BusinessContextState> implements BusinessContextCubit {
  _Business()
      : super(const BusinessContextLoaded(businessId: 'b', businessName: 'Oak', allBusinesses: <BusinessSummary>[]));
  @override
  String get currencyCode => 'EGP';
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Tts extends ValueNotifier<String?> implements AiTtsService {
  _Tts() : super(null);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

const String _charts = '[{"id":"top_products","type":"bar","title":"Best sellers by revenue","unit":"money",'
    '"points":[{"label":"Handmade oak dining table with eight chairs","value":12500.5},'
    '{"label":"كرسي خشب زان مبطن بقماش كتان مستورد من إيطاليا","value":6250},{"label":"Lamp","value":-500}]}]';

void main() {
  setUpAll(() async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    await initializeDateFormatting();
    await loadScreenFonts();
    GetIt.instance.registerSingleton<BusinessContextCubit>(_Business());
  });
  tearDown(() => setNumberLanguage('en'));
  tearDownAll(GetIt.instance.reset);

  List<AnswerChart> charts() => (fromSse('done', '{"charts":$_charts}')! as AiStreamDoneEvent).charts;

  test('charts come with the answer, and what cannot be drawn is left out', () {
    final AnswerChart c = charts().single;
    expect((c.id, c.isMoney, c.points.length, c.share(6250)), ('top_products', true, 3, 6250 / 12500.5));
    expect(answerCharts(null), isEmpty);
    expect(answerCharts('x'), isEmpty);
    expect(
        answerCharts(<dynamic>[
          <String, dynamic>{
            'type': 'pie',
            'points': <dynamic>[
              <String, dynamic>{'label': 'a', 'value': 1},
              <String, dynamic>{'label': 'b', 'value': 2}
            ]
          },
          <String, dynamic>{
            'type': 'bar',
            'points': <dynamic>[
              <String, dynamic>{'label': 'a', 'value': 1},
              <String, dynamic>{'label': 'b', 'value': null}
            ]
          },
        ]),
        isEmpty);
    final ChatMessage asked = AiAskResultModel.fromJson(<String, dynamic>{
      'type': 'answer', 'answer': 'Hi', //
      'charts': <dynamic>[
        <String, dynamic>{
          'id': 'x', 'type': 'bar', 'title': 'T', 'unit': 'count', //
          'points': <dynamic>[
            <String, dynamic>{'label': 'a', 'value': 0},
            <String, dynamic>{'label': 'b', 'value': 0}
          ]
        }
      ]
    }).message;
    expect((asked.charts.single.isMoney, asked.charts.single.share(0)), (false, 0));
  });

  test('the table keeps names as text and values as numbers', () {
    final XlsxSheet s = chartSheet(lookupAppLocalizations(const Locale('ar')), charts().single);
    expect((s.rtl, s.columns.last.type), (true, CellType.money));
    expect(s.rows.first, <Object?>['Handmade oak dining table with eight chairs', 12500.5]);
  });

  Widget bubble({required bool withChart, String lang = 'en', bool dark = false, double text = 1}) {
    setNumberLanguage(lang);
    return screen(
      Scaffold(
        body: ListView(padding: const EdgeInsets.all(16), children: <Widget>[
          ChatBubble(
            tts: _Tts(),
            message: ChatMessage(
              id: 'a',
              role: ChatRole.assistant,
              content: lang == 'ar' ? 'هذه أكثر المنتجات مبيعًا.' : 'These sell best.',
              createdAt: DateTime(2026),
              charts: withChart ? charts() : const <AnswerChart>[],
            ),
          ),
        ]),
      ),
      lang: lang,
      dark: dark,
      text: text,
    );
  }

  testWidgets('a screen reader gets the name and the value of each bar', (WidgetTester tester) async {
    phone(tester);
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(bubble(withChart: true));
    await tester.pumpAndSettle();
    final SemanticsNode bar = tester.getSemantics(find.textContaining('Handmade oak'));
    expect(bar.label, contains('Handmade oak dining table with eight chairs'));
    expect(bar.label, contains('12,500.50'));
    handle.dispose();
  });

  testWidgets('an answer without charts looks as before', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(bubble(withChart: false));
    await tester.pumpAndSettle();
    expect(find.byType(AnswerChartCard), findsNothing);
  });

  testWidgets('the button offers a table and a PDF', (WidgetTester tester) async {
    phone(tester);
    await tester.pumpWidget(bubble(withChart: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save or send: Best sellers by revenue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Table for Excel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('raqimo-top_products.xlsx'), findsOneWidget);
  });

  for (final String lang in <String>['en', 'ar']) {
    testWidgets('the PDF in $lang', (WidgetTester tester) async {
      setNumberLanguage(lang);
      await tester.runAsync(() async {
        final Uint8List pdf = await chartPdf(
          lookupAppLocalizations(Locale(lang)),
          charts().single,
          business: lang == 'ar' ? 'محل تجريبي' : 'Sample shop',
          day: formatDate(DateTime(2026, 12, 30)),
          format: (double v) => formatMoney(v, currencyCode: 'EGP'),
        );
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
        final String? dir = Platform.environment['SCREENS_DIR'];
        if (dir != null) await File('$dir/chart_$lang.pdf').writeAsBytes(pdf);
      });
    });
  }

  for (final (String lang, bool dark, Size size, double text) in <(String, bool, Size, double)>[
    ('en', true, const Size(360, 700), 1),
    ('ar', false, const Size(360, 700), 1),
    ('ar', true, const Size(320, 700), 1.6),
  ]) {
    testWidgets('picture $lang $text', (WidgetTester tester) async {
      phone(tester, size);
      await shootFrame(tester, 'chart_${lang}_$text', bubble(withChart: true, lang: lang, dark: dark, text: text),
          const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  }
}
