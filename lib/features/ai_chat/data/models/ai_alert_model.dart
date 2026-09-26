import '../../domain/entities/ai_alert.dart';

/// Maps one alert object from `GET /ai/alerts` onto [AiAlert].
class AiAlertModel extends AiAlert {
  const AiAlertModel({
    required super.type,
    required super.severity,
    required super.title,
    required super.titleAr,
    required super.body,
    required super.bodyAr,
    super.data,
  });

  factory AiAlertModel.fromJson(Map<String, dynamic> json) {
    return AiAlertModel(
      type: json['type'] as String? ?? 'note',
      severity: _severity(json['severity'] as String?),
      title: json['title'] as String? ?? '',
      titleAr: json['titleAr'] as String? ?? '',
      body: json['body'] as String? ?? '',
      bodyAr: json['bodyAr'] as String? ?? '',
      data: (json['data'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{},
    );
  }

  static AiAlertSeverity _severity(String? raw) {
    switch (raw) {
      case 'high':
        return AiAlertSeverity.high;
      case 'low':
        return AiAlertSeverity.low;
      case 'medium':
      default:
        return AiAlertSeverity.medium;
    }
  }
}
