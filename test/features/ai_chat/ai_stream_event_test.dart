import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/ai_chat/data/models/ai_stream_event.dart';
import 'package:raqimo/features/ai_chat/domain/entities/chat_message.dart';

void main() {
  group('fromSse', () {
    test('parses run event', () {
      final event = fromSse('run', '{"runId":"abc123"}');
      expect(event, isA<AiStreamRunEvent>());
      expect((event as AiStreamRunEvent).runId, 'abc123');
    });

    test('parses answer delta event', () {
      final event = fromSse('answer', '{"delta":"Hello "}');
      expect(event, isA<AiStreamAnswerDeltaEvent>());
      expect((event as AiStreamAnswerDeltaEvent).delta, 'Hello ');
    });

    test('parses step event running', () {
      final event = fromSse('step',
          '{"id":"s1","kind":"read","label":"Reading expenses","status":"running"}');
      expect(event, isA<AiStreamStepEvent>());
      final step = (event as AiStreamStepEvent).step;
      expect(step.status, AgentStepStatus.running);
      expect(step.label, 'Reading expenses');
    });

    test('parses step event done with summary', () {
      final event = fromSse('step',
          '{"id":"s1","kind":"read","label":"Done","status":"done","durationMs":420,"summary":"12 found"}');
      final step = (event as AiStreamStepEvent).step;
      expect(step.status, AgentStepStatus.done);
      expect(step.durationMs, 420);
      expect(step.summary, '12 found');
    });

    test('parses plan event', () {
      final event = fromSse('plan',
          '{"id":"p1","intent":"close the deal","steps":[{"n":1,"text":"Read contacts","tool":"list_contacts"},{"n":2,"text":"Draft answer"}]}');
      expect(event, isA<AiStreamPlanEvent>());
      final plan = (event as AiStreamPlanEvent).plan;
      expect(plan.steps.length, 2);
      expect(plan.steps[0].tool, 'list_contacts');
    });

    test('parses proposal event', () {
      final event = fromSse('proposal',
          '{"id":"pr1","tool":"create_invoice","summary":"Invoice 500 EGP","problems":[]}');
      expect(event, isA<AiStreamProposalEvent>());
      final p = (event as AiStreamProposalEvent).proposal;
      expect(p.kind, ProposalKind.invoice);
      expect(p.summary, 'Invoice 500 EGP');
      expect(p.problems, isEmpty);
    });

    test('parses done event with citations and suggestions', () {
      final event = fromSse('done',
          '{"conversationId":"cid1","citations":[{"id":"c1","title":"Expenses","href":"/app/expenses"}],"suggestions":["How does this compare to last month?"]}');
      expect(event, isA<AiStreamDoneEvent>());
      final done = event as AiStreamDoneEvent;
      expect(done.conversationId, 'cid1');
      expect(done.citations.length, 1);
      expect(done.citations[0].title, 'Expenses');
      expect(done.suggestions.length, 1);
    });

    test('parses error event', () {
      final event = fromSse('error', '{"code":"ai_daily_limit","message":"Limit reached"}');
      expect(event, isA<AiStreamErrorEvent>());
      expect((event as AiStreamErrorEvent).code, 'ai_daily_limit');
    });

    test('returns null for unknown events', () {
      final event = fromSse('reasoning', '{"text":"thinking..."}');
      // reasoning is not surfaced to cubit; we drop it
      expect(event, isNull);
    });

    test('returns null for malformed JSON', () {
      final event = fromSse('answer', 'not json');
      expect(event, isNull);
    });

    test('returns null for missing required fields', () {
      final event = fromSse('step', '{"id":"s1"}'); // missing label
      expect(event, isNull);
    });

    test('suggestions capped at 3', () {
      final event = fromSse('done',
          '{"suggestions":["a","b","c","d","e"]}');
      expect((event as AiStreamDoneEvent).suggestions.length, 3);
    });
  });
}
