import 'dart:math' as math;

/// Great-circle distance in metres between two lat/lng points (haversine).
/// Pure: no Flutter, no I/O. Same point returns 0.
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const double earthRadiusM = 6371000.0;
  final double dLat = _rad(lat2 - lat1);
  final double dLng = _rad(lng2 - lng1);
  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return earthRadiusM * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _rad(double deg) => deg * math.pi / 180.0;
