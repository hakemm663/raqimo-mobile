import '../../workspace/domain/entities/workspace_entities.dart';
import '../domain/ai_brief.dart';
import '../domain/checklist.dart';

String _text(Object? v) => v is String ? v : '';
String? _textOrNull(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
int? _int(Object? v) => v is num ? v.toInt() : null;
T _of<T extends Enum>(List<T> all, Object? name, T other) =>
    all.firstWhere((T e) => e.name == name, orElse: () => other);

/// `GET /businesses/profile`: camelCase, unlike most answers.
AiBrief briefFromJson(Map<String, dynamic> j) => AiBrief(
      website: _text(j['websiteUrl']),
      about: _text(j['about']),
      idealCustomer: _text(j['idealCustomer']),
      questions: <LeadQuestion>[
        for (final Object? q
            in j['qualifyingQuestions'] is List ? j['qualifyingQuestions'] as List<Object?> : const <Object?>[])
          if (q is Map && _textOrNull(q['key']) != null && _textOrNull(q['question']) != null)
            LeadQuestion(key: _text(q['key']), question: _text(q['question']), required: q['required'] == true),
      ],
      autonomy: _of(AiAutonomy.values, j['aiAutonomy'], AiAutonomy.approve),
      status: _of(KnowledgeStatus.values, j['knowledgeStatus'], KnowledgeStatus.idle),
      error: _textOrNull(j['knowledgeError']),
      pages: _int(j['knowledgePages']) ?? 0,
      learnedAt: DateTime.tryParse(_text(j['knowledgeUpdatedAt']))?.toLocal(),
      available: j['available'] != false,
    );

/// `PUT /businesses/profile`. The sales playbook is left out, so what the
/// website keeps there stays.
Map<String, dynamic> briefToJson(AiBrief b, {required bool withAutonomy}) => <String, dynamic>{
      'websiteUrl': b.website.trim().isEmpty ? null : b.website.trim(),
      'about': b.about.trim(),
      'idealCustomer': b.idealCustomer.trim(),
      'qualifyingQuestions': <Map<String, dynamic>>[
        for (final LeadQuestion q in b.questions)
          <String, dynamic>{'key': q.key, 'question': q.question, if (q.required) 'required': true},
      ],
      if (withAutonomy) 'aiAutonomy': b.autonomy.name,
    };

KnowledgeItem knowledgeFromJson(Map<String, dynamic> j) => KnowledgeItem(
      id: _text(j['id']),
      title: _textOrNull(j['title']) ?? _text(j['sourceUrl']),
      kind: _of(KnowledgeKind.values, j['kind'], KnowledgeKind.page),
      excerpt: _text(j['content']),
      source: _textOrNull(j['sourceUrl']),
    );

/// A row of `task_templates`: snake_case, its steps too.
Checklist checklistFromJson(Map<String, dynamic> j) => Checklist(
      id: _text(j['id']),
      name: _text(j['name']),
      trigger: ChecklistTrigger.values
          .firstWhere((ChecklistTrigger t) => t.api == j['trigger'], orElse: () => ChecklistTrigger.manual),
      active: j['active'] != false,
      steps: <ChecklistStep>[
        for (final Object? s in j['items'] is List ? j['items'] as List<Object?> : const <Object?>[])
          if (s is Map)
            ChecklistStep(
              title: _text(s['title']),
              role: WorkRole.values.where((WorkRole r) => r.name == s['role']).firstOrNull,
              jobTitle: _textOrNull(s['job_title']),
              condition: _textOrNull(s['condition']),
              dueDays: _int(s['due_days']) ?? 0,
              priority: _of(StepPriority.values, s['priority'], StepPriority.medium),
              description: _textOrNull(s['description']),
              estimateMinutes: _int(s['estimate_minutes']),
            ),
      ],
    );

/// The body for creating and changing: camelCase, empty values as null.
Map<String, dynamic> checklistToJson(Checklist c) => <String, dynamic>{
      'name': c.name.trim(),
      'trigger': c.trigger.api,
      'active': c.active,
      'items': <Map<String, dynamic>>[
        for (final ChecklistStep s in c.steps)
          <String, dynamic>{
            'title': s.title.trim(),
            'role': s.role?.name,
            'jobTitle': s.jobTitle,
            'condition': s.condition,
            'dueDays': s.dueDays,
            'priority': s.priority.name,
            'description': s.description,
            'estimateMinutes': s.estimateMinutes,
          },
      ],
    };
