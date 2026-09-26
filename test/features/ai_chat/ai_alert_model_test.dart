import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/ai_chat/data/models/ai_alert_model.dart';
import 'package:raqimo/features/ai_chat/domain/entities/ai_alert.dart';

void main() {
  group('AiAlertModel.fromJson', () {
    test('maps a full alert object including bilingual copy', () {
      final AiAlertModel a = AiAlertModel.fromJson(<String, dynamic>{
        'type': 'overdue_invoices',
        'severity': 'high',
        'title': '2 Overdue Invoices',
        'titleAr': 'فاتورتان متأخرتان',
        'body': 'You have overdue invoices.',
        'bodyAr': 'لديك فواتير متأخرة.',
        'data': <String, dynamic>{'count': 2},
      });

      expect(a.type, 'overdue_invoices');
      expect(a.severity, AiAlertSeverity.high);
      expect(a.title, '2 Overdue Invoices');
      expect(a.titleAr, 'فاتورتان متأخرتان');
      expect(a.data['count'], 2);
    });

    test('defaults an unknown or missing severity to medium', () {
      expect(
        AiAlertModel.fromJson(<String, dynamic>{}).severity,
        AiAlertSeverity.medium,
      );
      expect(
        AiAlertModel.fromJson(<String, dynamic>{'severity': 'bogus'}).severity,
        AiAlertSeverity.medium,
      );
    });
  });
}
