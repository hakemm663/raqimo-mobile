import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../../../core/utils/bi_text.dart';
import '../domain/entities/live_view.dart';

/// `GET /workflows/live` (live-view.ts). Owner and admin only.
class LiveRemoteDataSource {
  const LiveRemoteDataSource(this._c);
  final BackendApiClient _c;

  Future<LiveView> now() async => liveViewFromJson(unwrapObject(await _c.get('/workflows/live')));
}

LiveView liveViewFromJson(Map<String, dynamic> j) {
  Iterable<Map<String, dynamic>> rows(String key) =>
      (j[key] as List<dynamic>? ?? const <dynamic>[]).whereType<Map<String, dynamic>>();
  final LiveView view = LiveView(
    at: (DateTime.tryParse('${j['at']}') ?? DateTime.now()).toLocal(),
    currency: j['currency'] as String? ?? 'EGP',
    // A place or a movement this version does not know is left out.
    places: <LivePlace>[
      for (final Map<String, dynamic> p in rows('places'))
        if (Place.values.asNameMap()[p['key']] case final Place place)
          (place: place, count: (p['count'] as num).toInt(), needsYou: (p['needsYou'] as num).toInt()),
    ],
    moves: <LiveMove>[
      for (final Map<String, dynamic> m in rows('moves'))
        if ((Place.values.asNameMap()[m['to']], MoveKind.values.asNameMap()[m['kind']])
            case (final Place to, final MoveKind kind))
          LiveMove(
            id: m['id'] as String,
            at: DateTime.parse(m['at'] as String).toLocal(),
            to: to,
            kind: kind,
            title: BiText.fromJson(m['title']),
            amount: (m['amount'] as num?)?.toDouble(),
          ),
    ],
  );
  return j['empty'] == true ? exampleOf(view) : view;
}
