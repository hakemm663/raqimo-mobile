import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/entities/waiting_card.dart';
import 'waiting_model.dart';

class WaitingRemoteDataSource {
  const WaitingRemoteDataSource(this._client);
  final BackendApiClient _client;

  Future<List<WaitingCard>> getCards() async => <WaitingCard>[
        for (final dynamic i
            in unwrapObject(await _client.get('/workflows/waiting'))['items'] as List<dynamic>? ?? const <dynamic>[])
          waitingCardFromJson(i as Map<String, dynamic>),
      ];

  Future<WaitingAnswer> answer(String id, {required bool approve, String? note}) async =>
      waitingAnswerFromJson(unwrapObject(await _client.post('/workflows/waiting/$id',
          body: <String, dynamic>{'approve': approve, if (note != null) 'note': note})));
}
