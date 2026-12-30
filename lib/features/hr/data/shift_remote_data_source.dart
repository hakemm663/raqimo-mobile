import '../../../core/api/backend_api_client.dart';
import '../domain/entities/shift.dart';

/// /hr/shifts (hr-people.controller.ts, ShiftDto).
class ShiftRemoteDataSource {
  const ShiftRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<List<Shift>> shifts() async =>
      (await _c.get('/hr/shifts') as List<dynamic>).map((dynamic e) => shiftFrom(e as Map<String, dynamic>)).toList();

  Future<void> save(Shift s) async {
    final Map<String, dynamic> body = shiftBody(s);
    s.isNew ? await _c.post('/hr/shifts', body: body) : await _c.put('/hr/shifts/${s.id}', body: body);
  }

  Future<void> remove(String id) async => _c.delete('/hr/shifts/$id');
}

Shift shiftFrom(Map<String, dynamic> j) => Shift(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      start: j['startTime'] as String? ?? '',
      end: j['endTime'] as String? ?? '',
      workDays: <int>{for (final dynamic d in j['workDays'] as List<dynamic>? ?? const <dynamic>[]) (d as num).toInt()},
      graceMinutes: (j['graceMinutes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> shiftBody(Shift s) => <String, dynamic>{
      'name': s.name.trim(),
      'startTime': s.start,
      'endTime': s.end,
      'workDays': s.workDays.toList()..sort(),
      'graceMinutes': s.graceMinutes,
    };
