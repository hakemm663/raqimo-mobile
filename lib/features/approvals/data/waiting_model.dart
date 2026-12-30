import '../../../core/utils/bi_text.dart';
import '../domain/entities/waiting_card.dart';

String? _text(dynamic v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
double? _number(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};

/// An item of `GET /workflows/waiting`.
WaitingCard waitingCardFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> d = _map(j['data']);
  return WaitingCard(
    id: j['id'] as String,
    source: j['source'] == 'ai' ? WaitingSource.ai : WaitingSource.workflow,
    kind: j['kind'] as String? ?? '',
    title: BiText.fromJson(j['title']),
    detail: BiText.fromJson(j['detail']),
    createdAt: DateTime.tryParse('${j['createdAt']}')?.toLocal() ?? DateTime.now(),
    expiresAt: DateTime.tryParse('${j['expiresAt']}')?.toLocal(),
    lines: <WaitingLine>[
      for (final dynamic l in d['lines'] is List ? d['lines'] as List<dynamic> : const <dynamic>[])
        if (l is Map<String, dynamic>)
          (name: l['name'] as String? ?? '—', quantity: _number(l['qty']) ?? 0, unitPrice: _number(l['unitPrice'])),
    ],
    total: _number(d['total']),
    currency: _text(d['currency']),
    isQuote: d['path'] == 'quote',
    address: _text(d['address']),
    startWeek: _text(d['startWeek']),
    notes: _text(d['notes']),
    caption: _text(d['caption']),
    conversationId: _text(d['conversationId']),
  );
}

/// The answer of `POST /workflows/waiting/:id`.
WaitingAnswer waitingAnswerFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> run = _map(j['run']);
  return WaitingAnswer(
    outcome: _text(run['outcome']),
    subjectType: _text(run['subject_type']),
    subjectId: _text(run['subject_id']),
  );
}
