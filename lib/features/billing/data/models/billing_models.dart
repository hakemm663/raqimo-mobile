import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';

List<String> _texts(dynamic v) => v is List ? v.whereType<String>().toList() : const <String>[];
Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const <String, dynamic>{};
int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v');

Plan planFromJson(Map<String, dynamic> j) => Plan(
      id: j['id'] as String,
      nameEn: j['nameEn'] as String? ?? '',
      nameAr: j['nameAr'] as String? ?? '',
      priceEgp: (j['priceEgp'] as num?)?.toDouble() ?? 0,
      featuresEn: _texts(j['featuresEn']),
      featuresAr: _texts(j['featuresAr']),
      cardPayments: j['cardPaymentsAvailable'] == true,
    );

/// GET /billing/access. After the end `plan` says 'expired'; `displayPlan`
/// still names what it was.
Subscription subscriptionFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> limits = _map(j['limitations']);
  return Subscription(
    plan: j['displayPlan'] as String? ?? j['plan'] as String? ?? 'expired',
    isActive: j['isActive'] == true,
    isTrial: j['isTrial'] == true,
    trialDaysLeft: _int(j['trialDaysLeft']),
    periodEnd: DateTime.tryParse('${j['periodEnd']}')?.toLocal(),
    cancelAtPeriodEnd: j['cancelAtPeriodEnd'] == true,
    cardLast4: _map(j['card'])['last4'] as String?,
    invoiceLimit: _int(limits['invoiceLimit']),
    teamLimit: _int(limits['teamMembersLimit']),
  );
}

/// GET /ai/hub.
PlanUse aiUseFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> a = _map(j['allowance']);
  return (used: _int(a['usedToday']) ?? 0, limit: _int(a['limit']));
}

/// GET /social/usage: one row for each kind of message.
int whatsAppMessagesFromJson(Map<String, dynamic> j) =>
    (_map(j['summary'])['rows'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>()
        .where((Map<String, dynamic> r) => r['source'] == 'whatsapp')
        .fold(0, (int n, Map<String, dynamic> r) => n + (_int(r['count']) ?? 0));
