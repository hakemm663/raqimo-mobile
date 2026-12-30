import '../../../core/utils/bi_text.dart';
import '../domain/entities/flow_run.dart';
import '../domain/entities/workflow.dart';

Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};
List<Map<String, dynamic>> _maps(dynamic v) =>
    <Map<String, dynamic>>[if (v is List<dynamic>) ...v.whereType<Map<String, dynamic>>()];
DateTime _time(dynamic v) => (DateTime.tryParse('$v') ?? DateTime.now()).toLocal();
T? _named<T extends Enum>(List<T> values, dynamic name) {
  for (final T v in values) {
    if (v.name == name) return v;
  }
  return null;
}

FlowStepKind _kind(dynamic v) => _named(FlowStepKind.values, v) ?? FlowStepKind.action;

/// `GET /workflows`.
MyWorkflows myWorkflowsFromJson(Map<String, dynamic> j) => (
      stopped: j['stopped'] == true,
      workflows: <Workflow>[for (final Map<String, dynamic> w in _maps(j['workflows'])) _workflow(w)],
    );

Workflow _workflow(Map<String, dynamic> j) {
  final Map<String, dynamic> config = _map(j['config']);
  final Map<String, dynamic> month = _map(j['last30Days']);
  int count(String key) => (month[key] as num?)?.toInt() ?? 0;
  return Workflow(
    key: j['key'] as String,
    label: BiText.fromJson(j['label']),
    builtIn: j['runs'] == 'built_in',
    mode: _named(FlowMode.values, j['mode']),
    autoUpTo: (config['autoUpTo'] as num?)?.toDouble(),
    holdMinutes: (config['holdMinutes'] as num?)?.toInt(),
    sellFromStock: config['path'] == 'order',
    steps: <FlowStep>[
      for (final Map<String, dynamic> s in _maps(j['steps']))
        (key: s['key'] as String? ?? '', kind: _kind(s['kind']), label: BiText.fromJson(s['label'])),
    ],
    started: count('started'),
    waiting: count('waiting'),
    failed: count('failed'),
  );
}

/// A row of `GET /workflows/runs`, or the whole of `GET /workflows/runs/:id`.
FlowRun flowRunFromJson(Map<String, dynamic> j) => FlowRun(
      id: j['id'] as String,
      workflow: j['workflow'] as String? ?? '',
      status: _named(RunStatus.values, j['status']) ?? RunStatus.running,
      title: BiText.fromJson(j, en: 'title_en', ar: 'title_ar'),
      updatedAt: _time(j['updated_at'] ?? j['created_at']),
      outcome: j['outcome'] as String?,
      subjectType: j['subject_type'] as String?,
      subjectId: j['subject_id'] as String?,
      conversationId: j['conversation_id'] as String?,
      steps: <RunStep>[
        for (final Map<String, dynamic> s
            in _maps(j['steps'])..sort((Map<String, dynamic> a, Map<String, dynamic> b) => _seq(a).compareTo(_seq(b))))
          _step(s),
      ],
    );

int _seq(Map<String, dynamic> j) => (j['seq'] as num?)?.toInt() ?? 0;

RunStep _step(Map<String, dynamic> j) {
  final String? note = j['note'] as String?;
  return RunStep(
    id: j['id'] as String,
    kind: _kind(j['kind']),
    // A refused or forgotten question ended the run there.
    state: j['decision'] == 'rejected' || j['decision'] == 'expired'
        ? RunStepState.failed
        : _named(RunStepState.values, j['status']) ?? RunStepState.done,
    label: BiText.fromJson(j, en: 'label_en', ar: 'label_ar'),
    detail: BiText.fromJson(j, en: 'detail_en', ar: 'detail_ar'),
    at: _time(j['decided_at'] ?? j['created_at']),
    note: note == null || note.trim().isEmpty ? null : note.trim(),
  );
}
