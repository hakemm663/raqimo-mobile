import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 24, 20);
  Delivery d(int? eta, Duration ago) =>
      Delivery(id: 'd', status: 'in_transit', etaMinutes: eta, courierSeenAt: now.subtract(ago));

  test('shows a believable, fresh time', () {
    expect(d(25, const Duration(minutes: 2)).freshEta(now), 25);
  });

  test('hides a time from a wrong position', () {
    expect(d(44163, const Duration(minutes: 2)).freshEta(now), isNull);
  });

  test('hides a time from an old position', () {
    expect(d(25, const Duration(minutes: 11)).freshEta(now), isNull);
  });
}
