import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/proposal.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../models/proposal_model.dart';

class ProposalRemoteDataSource {
  const ProposalRemoteDataSource(this._client);
  final BackendApiClient _client;

  /// This list counts its pages itself: `{total, page, limit, items}`.
  Future<List<Proposal>> getAll() async {
    final List<Proposal> all = <Proposal>[];
    for (int page = 1;; page++) {
      final Map<String, dynamic> j = unwrapObject(
          await _client.get('/proposals', query: <String, String?>{'page': '$page', 'limit': '100'}));
      final List<dynamic> rows = j['items'] as List<dynamic>? ?? const <dynamic>[];
      all.addAll(rows.cast<Map<String, dynamic>>().map(proposalFromJson));
      if (rows.isEmpty || all.length >= ((j['total'] as num?)?.toInt() ?? 0)) return all;
    }
  }

  Future<Proposal> getOne(String id) async => proposalFromJson(unwrapObject(await _client.get('/proposals/$id')));

  Future<Proposal> save(ProposalDraft d, {String? id}) async => proposalFromJson(unwrapObject(id == null
      ? await _client.post('/proposals', body: proposalToJson(d, isNew: true))
      : await _client.patch('/proposals/$id', body: proposalToJson(d, isNew: false))));

  Future<Proposal> move(String id, ProposalMove m) async =>
      proposalFromJson(unwrapObject(await _client.post('/proposals/$id/${m.name}')));

  Future<String> toInvoice(String id) async {
    final Map<String, dynamic> j = unwrapObject(await _client.post('/proposals/$id/convert'));
    return (j['invoice'] as Map<String, dynamic>)['id'] as String;
  }

  Future<void> delete(String id) => _client.delete('/proposals/$id');
}
