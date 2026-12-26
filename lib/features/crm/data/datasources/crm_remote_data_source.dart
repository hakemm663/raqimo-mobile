import '../../../../core/api/api_response.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../domain/entities/crm.dart';
import '../../domain/entities/sales_overview.dart';
import '../models/crm_models.dart';

class CrmRemoteDataSource {
  const CrmRemoteDataSource(this._client, {required this.userId});
  final BackendApiClient _client;

  /// The signed-in user, asked for at every call: people switch accounts.
  final String? Function() userId;

  Future<List<Map<String, dynamic>>> _list(String path, Map<String, String?> query) async =>
      unwrapList(await _client.getAll(path, query: query)).cast<Map<String, dynamic>>();

  Future<List<Deal>> getDeals({required bool mine}) async =>
      (await _list('/crm/deals', <String, String?>{if (mine) 'ownerUserId': userId()})).map(dealFromJson).toList();

  Future<Deal> getDeal(String id) async => dealFromJson(unwrapObject(await _client.get('/crm/deals/$id')));

  Future<Deal> saveDeal(DealDraft draft, {String? id}) async => dealFromJson(unwrapObject(id == null
      ? await _client.post('/crm/deals', body: dealToJson(draft, isNew: true))
      : await _client.patch('/crm/deals/$id', body: dealToJson(draft, isNew: false))));

  Future<DealMove> moveDeal(String id, DealStage stage, {String? lostReason}) async {
    final Map<String, dynamic> j = unwrapObject(await _client.post('/crm/deals/$id/stage',
        body: <String, dynamic>{'stage': stage.api, if (lostReason != null) 'lostReason': lostReason}));
    final dynamic auto = j['automation'];
    return (
      deal: dealFromJson(j),
      tasksCreated: auto is Map ? (auto['tasksCreated'] as num?)?.toInt() ?? 0 : 0,
      projectCreated: auto is Map && auto['projectCreated'] == true,
    );
  }

  Future<String> invoiceDeal(String id) async {
    final Map<String, dynamic> j =
        unwrapObject(await _client.post('/crm/deals/$id/invoice', body: <String, dynamic>{'status': 'draft'}));
    return (j['invoice'] as Map<String, dynamic>)['id'] as String;
  }

  Future<void> deleteDeal(String id) => _client.delete('/crm/deals/$id');

  Future<List<CrmActivity>> getActivities(
          {required String state, String? dealId, String? customerId, bool mine = false}) async =>
      (await _list('/crm/activities', <String, String?>{
        'state': state,
        if (dealId != null) 'dealId': dealId,
        if (customerId != null) 'customerId': customerId,
        if (mine) 'assignee': 'me',
      }))
          .map(activityFromJson)
          .toList();

  Future<void> addActivity(ActivityLink link, ActivityKind kind, String title, {String? body, DateTime? dueAt}) =>
      _client.post('/crm/activities', body: <String, dynamic>{
        'title': title,
        'kind': kind.api,
        if (body != null) 'body': body,
        if (link.customerId != null) 'customerId': link.customerId,
        if (link.dealId != null) 'dealId': link.dealId,
        if (link.companyId != null) 'companyId': link.companyId,
        if (dueAt != null) 'dueAt': dueAt.toUtc().toIso8601String() else 'logged': true,
      });

  Future<void> updateActivity(String id, {bool? done, DateTime? dueAt}) =>
      _client.patch('/crm/activities/$id', body: <String, dynamic>{
        if (done != null) 'done': done,
        if (dueAt != null) 'dueAt': dueAt.toUtc().toIso8601String(),
      });

  Future<List<Contact>> getContacts({Lifecycle? lifecycle}) async =>
      (await _list('/customers', <String, String?>{'sort': 'recent', if (lifecycle != null) 'stage': lifecycle.api}))
          .map(contactFromJson)
          .toList();

  Future<Contact> getContact(String id) async => contactFromJson(unwrapObject(await _client.get('/customers/$id')));

  Future<Contact> saveLead(LeadDraft draft, {String? id}) async => contactFromJson(unwrapObject(id == null
      ? await _client.post('/customers', body: leadToJson(draft, isNew: true))
      : await _client.patch('/customers/$id', body: leadToJson(draft, isNew: false))));

  Future<void> setLeadStatus(String id, LeadStatus status) =>
      _client.patch('/customers/$id', body: <String, dynamic>{'leadStatus': status.api});

  Future<String?> qualifyLead(String id,
          {String? company, String? dealTitle, double? dealValue, DateTime? expectedClose}) async =>
      unwrapObject(await _client.post('/crm/leads/$id/convert', body: <String, dynamic>{
        if (company != null) 'companyName': company,
        if (dealTitle != null) 'dealTitle': dealTitle,
        if (dealValue != null) 'dealValue': dealValue,
        if (expectedClose != null) 'expectedClose': dayToApi(expectedClose),
      }))['dealId'] as String?;

  Future<Map<String, String>> getPeople() async => <String, String>{
        for (final Map<String, dynamic> r in unwrapList(await _client.get('/team')).cast<Map<String, dynamic>>())
          if (r['fullName'] case final String name) r['userId'] as String: name,
      };

  Future<SalesOverview> getOverview() async => salesOverviewFromJson(unwrapObject(await _client.get('/crm/overview')));
}
