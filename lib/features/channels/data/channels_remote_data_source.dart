import '../../../core/api/api_response.dart';
import '../../../core/api/backend_api_client.dart';
import '../domain/channels.dart';
import 'channels_models.dart';

class ChannelsRemoteDataSource {
  const ChannelsRemoteDataSource(this._client);
  final BackendApiClient _client;

  static String _channel(String id) => '/social/channels/$id';

  Future<ChannelList> getChannels() async => channelListFromJson(unwrapObject(await _client.get('/social/status')));

  Future<void> setAi(String id, AiMode mode, String? instructions) =>
      _client.patch(_channel(id), body: <String, dynamic>{'aiMode': mode.name, 'aiInstructions': instructions});

  Future<FirstQuestions> getQuestions(String id) async =>
      questionsFromJson(unwrapObject(await _client.get('${_channel(id)}/starters')));
  Future<void> setQuestions(String id, List<String> questions) =>
      _client.put('${_channel(id)}/starters', body: <String, dynamic>{'questions': questions});

  Future<ChannelCatalogue> getCatalogue(String id) async =>
      catalogueFromJson(unwrapObject(await _client.get('${_channel(id)}/catalog')));
  Future<void> setCatalogue(String id, String? number, {required bool shown}) => _client.put('${_channel(id)}/catalog',
      body: <String, dynamic>{'catalogId': number, if (number != null) 'visible': shown});

  Future<AdsReport> getAds(int days) async => adsFromJson(
      unwrapObject(await _client.get('/social/ads/insights', query: <String, String?>{'days': '$days'})), days);
}
