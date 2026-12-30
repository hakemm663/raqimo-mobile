import '../domain/entities/workspace_entities.dart';

/// One row of GET /hr/employees/:id/documents.
HrDocument hrDocumentFrom(Map<String, dynamic> j) => HrDocument(
      id: j['id'] as String,
      title: j['title'] as String? ?? '',
      category: j['category'] as String? ?? 'other',
      createdAt: _time(j['createdAt']) ?? DateTime.now(),
      expiresOn: _date(j['expiresOn']),
    );

/// One row of GET /hr/reviews.
HrReview hrReviewFrom(Map<String, dynamic> j) => HrReview(
      id: j['id'] as String,
      period: j['period'] as String? ?? '',
      rating: _int(j['rating']) ?? 0,
      strengths: _str(j['strengths']),
      improvements: _str(j['improvements']),
      createdAt: _time(j['createdAt']) ?? DateTime.now(),
    );

String? _str(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
int? _int(dynamic v) => (v as num?)?.toInt();
DateTime? _date(dynamic v) => v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;
DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
