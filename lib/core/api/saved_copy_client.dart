import '../cache/snapshot_store.dart';
import 'backend_api_client.dart';

/// Answers a GET from the copy saved on the device, never from the network.
///
/// A data source built on this client maps the saved JSON exactly as it maps a
/// live answer, so a screen can show the last known data at once and then ask
/// the server. Without a saved copy it throws, like being offline.
class SavedCopyClient extends BackendApiClient {
  SavedCopyClient({required super.businessIdProvider, required SnapshotStore this.store}) : super(snapshots: store);

  final SnapshotStore store;

  static const BackendApiException _none = BackendApiException(0, 'No saved copy.', isNetwork: true);

  @override
  Future<dynamic> get(String path, {Map<String, String?>? query}) async {
    final Object? json = await store.read(BackendApiClient.savedKey(path, query));
    if (json == null) throw _none;
    return json;
  }

  @override
  Future<dynamic> post(String path, {Object? body}) => throw UnsupportedError('Saved copies are read only');
  @override
  Future<dynamic> patch(String path, {Object? body}) => throw UnsupportedError('Saved copies are read only');
  @override
  Future<dynamic> put(String path, {Object? body}) => throw UnsupportedError('Saved copies are read only');
  @override
  Future<dynamic> delete(String path, {Object? body}) => throw UnsupportedError('Saved copies are read only');
}
