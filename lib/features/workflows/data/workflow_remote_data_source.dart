import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/entities/flow_run.dart';
import '../domain/entities/workflow.dart';
import 'workflow_model.dart';

/// /workflows (workflows.controller.ts). Owner and admin only.
class WorkflowRemoteDataSource {
  const WorkflowRemoteDataSource(this._c);
  final BackendApiClient _c;

  static const int pageSize = 30;

  Future<MyWorkflows> all() async => myWorkflowsFromJson(unwrapObject(await _c.get('/workflows')));

  Future<void> save(String key, FlowSettings s) => _c.put('/workflows/$key', body: <String, dynamic>{
        'mode': s.mode.name,
        if (s.autoUpTo != null) 'autoUpTo': s.autoUpTo,
        if (s.holdMinutes != null) 'holdMinutes': s.holdMinutes,
        if (s.sellFromStock != null) 'path': s.sellFromStock! ? 'order' : 'quote',
      });

  Future<void> stopAll({required bool stop}) =>
      _c.put('/workflows/all', body: <String, dynamic>{'mode': stop ? 'off' : 'auto'});

  Future<RunList> runs({RunStatus? status, int offset = 0}) async {
    final dynamic r = await _c.get('/workflows/runs', query: <String, String?>{
      'limit': '$pageSize',
      'offset': '$offset',
      if (status != null) 'status': status.name,
    });
    final List<FlowRun> rows = <FlowRun>[
      for (final dynamic x in unwrapList(r)) flowRunFromJson(x as Map<String, dynamic>),
    ];
    final dynamic page = r is Map ? r['pagination'] : null;
    return (runs: rows, total: page is Map ? (page['total'] as num?)?.toInt() ?? rows.length : rows.length);
  }

  Future<FlowRun> run(String id) async => flowRunFromJson(unwrapObject(await _c.get('/workflows/runs/$id')));
}
