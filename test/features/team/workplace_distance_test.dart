import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/team/domain/workplace_distance.dart';

void main() {
  group('distanceMeters', () {
    test('same point is 0', () {
      expect(distanceMeters(30.0444, 31.2357, 30.0444, 31.2357), 0);
    });

    test('about 100 m for a small eastward step', () {
      // 0.001036° of longitude at latitude 30 is ~100 m.
      final double d = distanceMeters(30.0, 31.0, 30.0, 31.001036);
      expect(d, closeTo(100, 5));
    });

    test('Cairo to Mountain View is about 12,000 km', () {
      final double d = distanceMeters(30.0444, 31.2357, 37.3861, -122.0839);
      expect(d / 1000, closeTo(12000, 600));
    });
  });
}
