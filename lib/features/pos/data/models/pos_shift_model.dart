import '../../domain/entities/pos_shift.dart';

double _d(Object? v) => (v as num?)?.toDouble() ?? 0;

class PosShiftModel extends PosShift {
  const PosShiftModel({
    required super.id,
    required super.openingCash,
    required super.openedAt,
    super.closedAt,
    super.cashier,
    super.salesCount,
    super.cashSales,
    super.otherSales,
    super.byMethod,
    super.cashRefunds,
    super.otherRefunds,
    super.returnsCount,
    super.expectedCash,
    super.countedCash,
    super.difference,
    super.notes,
  });

  /// openingCash is required: without it the drawer cannot be counted.
  factory PosShiftModel.fromJson(Map<String, dynamic> j) {
    if (j['openingCash'] == null) throw const FormatException('pos_shift_json missing openingCash');
    return PosShiftModel(
      id: j['id'] as String,
      openingCash: _d(j['openingCash']),
      openedAt: DateTime.parse(j['openedAt'] as String).toLocal(),
      closedAt: j['closedAt'] == null ? null : DateTime.parse(j['closedAt'] as String).toLocal(),
      cashier: j['cashier'] as String?,
      salesCount: (j['salesCount'] as num?)?.toInt() ?? 0,
      cashSales: _d(j['cashSales']),
      otherSales: _d(j['otherSales']),
      byMethod: <String, double>{
        for (final MapEntry<dynamic, dynamic> e
            in (j['byMethod'] as Map<dynamic, dynamic>? ?? const <dynamic, dynamic>{}).entries)
          e.key as String: _d(e.value),
      },
      cashRefunds: _d(j['cashRefunds']),
      otherRefunds: _d(j['otherRefunds']),
      returnsCount: (j['returnsCount'] as num?)?.toInt() ?? 0,
      expectedCash: (j['expectedCash'] as num?)?.toDouble(),
      countedCash: (j['countedCash'] as num?)?.toDouble(),
      difference: (j['difference'] as num?)?.toDouble(),
      notes: j['notes'] as String?,
    );
  }
}
