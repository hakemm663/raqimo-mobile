import '../../domain/entities/account_readiness.dart';

/// Maps `GET /notifications/account-health`:
/// `{ percent, completed, total, missing: [{ key, labelEn, labelAr, done }] }`.
class AccountReadinessModel extends AccountReadiness {
  const AccountReadinessModel({
    required super.percent,
    required super.completed,
    required super.total,
    required super.missing,
  });

  factory AccountReadinessModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawMissing =
        (json['missing'] as List<dynamic>?) ?? const <dynamic>[];
    final List<ReadinessItem> missing = rawMissing
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> e) {
          final Map<String, dynamic> m = Map<String, dynamic>.from(e);
          return ReadinessItem(
            key: m['key'] as String? ?? '',
            labelEn: m['labelEn'] as String? ?? '',
            labelAr: m['labelAr'] as String? ?? '',
          );
        })
        .toList(growable: false);

    return AccountReadinessModel(
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      missing: missing,
    );
  }
}
