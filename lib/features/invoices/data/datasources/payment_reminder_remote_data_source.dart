import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/payment_reminders.dart';

/// /invoice-reminders (invoice-reminders.controller.ts).
class PaymentReminderRemoteDataSource {
  const PaymentReminderRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<ReminderSettings> settings() async =>
      reminderSettingsFromJson(await _c.get('/invoice-reminders/settings') as Map<String, dynamic>);

  Future<List<ReminderEntry>> log() async => <ReminderEntry>[
        for (final dynamic r
            in unwrapList(await _c.get('/invoice-reminders', query: const <String, String?>{'limit': '30'})))
          reminderEntryFromJson(r as Map<String, dynamic>),
      ];

  /// Only what this page changes; the number, its message and the smallest
  /// amount stay as the server has them.
  Future<ReminderSettings> save(ReminderSettings s) async =>
      reminderSettingsFromJson(await _c.put('/invoice-reminders/settings', body: <String, dynamic>{
        'enabled': s.enabled,
        'offsets': s.days.toList()..sort(),
        'channels': <String>[if (s.email) 'email', if (s.whatsapp) 'whatsapp'],
        'language': s.arabic ? 'ar' : 'en',
      }) as Map<String, dynamic>);
}

ReminderSettings reminderSettingsFromJson(Map<String, dynamic> j) {
  final List<dynamic> channels = j['channels'] as List<dynamic>? ?? const <dynamic>[];
  return ReminderSettings(
    enabled: j['enabled'] == true,
    days: <int>{for (final dynamic d in j['offsets'] as List<dynamic>? ?? const <dynamic>[]) (d as num).toInt()},
    email: channels.contains('email'),
    whatsapp: channels.contains('whatsapp'),
    arabic: j['language'] != 'en',
    whatsappReady: j['whatsapp_channel_id'] != null && j['whatsapp_template'] != null,
  );
}

ReminderEntry reminderEntryFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic>? invoice = j['invoice'] as Map<String, dynamic>?;
  return (
    id: j['id'] as String,
    invoiceId: j['invoice_id'] as String,
    invoiceNumber: invoice?['invoice_number'] as String? ?? '',
    customerName: (invoice?['customer'] as Map<String, dynamic>?)?['name'] as String?,
    whatsapp: j['channel'] == 'whatsapp',
    outcome: switch (j['status']) {
      'sent' => ReminderOutcome.sent,
      'failed' => ReminderOutcome.failed,
      'skipped' => ReminderOutcome.skipped,
      _ => ReminderOutcome.waiting,
    },
    noAddress: j['error'] == 'no_email' || j['error'] == 'no_phone',
    at: DateTime.parse((j['sent_at'] ?? j['created_at']) as String).toLocal(),
  );
}
