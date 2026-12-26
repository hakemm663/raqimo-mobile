import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/settings/data/settings_models.dart';
import 'package:raqimo/features/settings/domain/ai_brief.dart';
import 'package:raqimo/features/settings/domain/checklist.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

void main() {
  test('the brief reads camelCase and keeps the autonomy to itself unless the owner changed it', () {
    final AiBrief b = briefFromJson(<String, dynamic>{
      'websiteUrl': 'https://a.example',
      'about': 'x',
      'idealCustomer': null,
      'aiAutonomy': 'auto',
      'knowledgeStatus': 'ready',
      'knowledgePages': 4,
      'knowledgeUpdatedAt': '2026-12-20T10:00:00Z',
      'available': true,
      'qualifyingQuestions': <Map<String, dynamic>>[
        <String, dynamic>{'key': 'q_a', 'question': 'A?', 'required': true},
        <String, dynamic>{'key': ''}
      ],
    });
    expect(b.autonomy, AiAutonomy.auto);
    expect(b.questions, const <LeadQuestion>[LeadQuestion(key: 'q_a', question: 'A?', required: true)]);
    expect(briefToJson(b, withAutonomy: false).containsKey('aiAutonomy'), isFalse);
    expect(briefToJson(b, withAutonomy: true)['aiAutonomy'], 'auto');
    expect(briefToJson(b.copyWith(website: ' '), withAutonomy: false)['websiteUrl'], isNull);
  });

  test('a checklist reads snake_case, sends camelCase and loses nothing it cannot edit', () {
    final Checklist c = checklistFromJson(<String, dynamic>{
      'id': 'c',
      'name': 'L',
      'trigger': 'invoice_paid',
      'active': false,
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'S',
          'role': 'accountant',
          'job_title': 'Lead',
          'condition': 'x',
          'due_days': 2,
          'priority': 'high',
          'description': 'd',
          'estimate_minutes': 30
        },
      ],
    });
    expect(c.trigger, ChecklistTrigger.invoicePaid);
    expect(c.steps.single.role, WorkRole.accountant);
    expect((checklistToJson(c)['items'] as List<Map<String, dynamic>>).single, <String, dynamic>{
      'title': 'S',
      'role': 'accountant',
      'jobTitle': 'Lead',
      'condition': 'x',
      'dueDays': 2,
      'priority': 'high',
      'description': 'd',
      'estimateMinutes': 30,
    });
  });

  test('question keys are what the server takes, never twice the same', () {
    final LeadQuestion a = LeadQuestion.create('ما ميزانيتك؟', const <LeadQuestion>[]);
    final LeadQuestion b = LeadQuestion.create('متى؟', <LeadQuestion>[a]);
    final LeadQuestion c =
        LeadQuestion.create('What is your budget for this very long project of yours?', const <LeadQuestion>[]);
    expect(<String>[a.key, b.key], <String>['q_custom', 'q_custom_2']);
    expect(c.key, matches(RegExp(r'^[a-z][a-z0-9_]{0,39}$')));
  });

  test('web addresses: https is added, nonsense refused', () {
    expect(websiteFrom('a.example'), 'https://a.example');
    expect(websiteFrom('http://a.example/x'), 'https://a.example/x');
    for (final String bad in <String>['', 'hello', 'a b.com', 'ftp://a.example', 'https://u:p@a.example']) {
      expect(websiteFrom(bad), isNull, reason: bad);
    }
  });
}
