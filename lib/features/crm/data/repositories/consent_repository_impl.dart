import 'package:fpdart/fpdart.dart';

import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/guard_api.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/consent.dart';
import '../../domain/repositories/consent_repository.dart';

class ConsentRepositoryImpl implements ConsentRepository {
  const ConsentRepositoryImpl(this._api);
  final BackendApiClient _api;

  @override
  Future<Either<Failure, Consents>> get(String customerId) =>
      guardApi(() async => consentsFromJson(unwrapObject(await _api.get('/customers/$customerId/consents'))));

  @override
  Future<Either<Failure, Consents>> add(String customerId, ConsentChannel channel, {required bool granted}) =>
      guardApi(() async => consentsFromJson(unwrapObject(await _api.post('/customers/$customerId/consents',
          body: <String, dynamic>{'channel': channel.name, 'granted': granted, 'source': 'in_person'}))));
}

/// The history is newest first, so the first row of a channel is its state.
Consents consentsFromJson(Map<String, dynamic> j) {
  final Consents out = <ConsentChannel, Consent>{};
  for (final dynamic row in j['history'] as List<dynamic>? ?? const <dynamic>[]) {
    final Map<String, dynamic> r = row as Map<String, dynamic>;
    final ConsentChannel? channel = ConsentChannel.values.asNameMap()[r['channel']];
    final DateTime? at = DateTime.tryParse(r['created_at'] as String? ?? '')?.toLocal();
    if (channel == null || at == null || out.containsKey(channel)) continue;
    out[channel] = Consent(granted: r['granted'] == true, at: at, byStop: r['source'] == 'opt_out');
  }
  return out;
}
