import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:raqimo/core/utils/web_link.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';
import 'package:raqimo/features/ai_chat/presentation/services/ai_tts_service.dart';
import 'package:raqimo/features/ai_chat/presentation/widgets/chat_bubble.dart';
import 'package:raqimo/l10n/app_localizations.dart';

class _Tts extends Fake implements AiTtsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets('an AI answer loads no picture by itself, and its links are checked', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ChatBubble(
            tts: _Tts(),
            message: ChatMessage(
              id: '1',
              role: ChatRole.assistant,
              content: 'Total ![chart](https://other.example/p.png?data=secret) and [open](intent://x)',
              createdAt: DateTime(2026),
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byWidgetPredicate((Widget w) => w is Image && w.image is NetworkImage), findsNothing);
    expect(find.text('chart'), findsOneWidget);
    final MarkdownWidget body = tester.widget(find.byType(MarkdownWidget));
    expect(body.config!.a.onTap, openWebLink);

    // The markdown list reports what is visible a moment later.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
