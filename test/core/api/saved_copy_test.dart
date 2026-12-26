import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/api/saved_copy_client.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/features/workspace/data/workspace_remote_data_source.dart';
import 'package:raqimo/features/workspace/data/workspace_repository_impl.dart';

void main() {
  late Directory tmp;
  late SnapshotStore store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('saved_copy');
    store = SnapshotStore(baseOverride: tmp)..setScope(userId: 'u1', businessId: 'a');
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  WorkspaceRepositoryImpl saved() =>
      WorkspaceRepositoryImpl(WorkspaceRemoteDataSource(SavedCopyClient(businessIdProvider: () => 'a', store: store)));

  test('a saved answer is mapped like a live one; no copy is a failure', () async {
    expect((await saved().tasks(mine: true)).isLeft(), isTrue);
    await store.write(
      BackendApiClient.savedKey('/work/tasks', <String, String?>{'assignee': 'me', 'due': 'open', 'limit': '100'}),
      <String, dynamic>{
        'data': <dynamic>[
          <String, dynamic>{'id': 't1', 'title': 'Call'}
        ],
      },
    );
    expect((await saved().tasks(mine: true)).toNullable()?.single.title, 'Call');
    expect((await saved().tasks(mine: false)).isLeft(), isTrue, reason: 'another filter, another copy');
  });

  test('an answer that arrives after switching business stays with the old one', () async {
    final SnapshotScope asked = store.scope;
    store.setScope(userId: 'u1', businessId: 'b');
    await store.write('k', <String, dynamic>{'v': 1}, scope: asked);
    expect(await store.read('k'), isNull);
    expect(await store.read('k', scope: asked), <String, dynamic>{'v': 1});
  });

  test('an answer that arrives after sign-out is dropped', () async {
    final SnapshotScope asked = store.scope;
    await store.clear();
    await store.write('k', <String, dynamic>{'v': 1}, scope: asked);
    store.setScope(userId: 'u1', businessId: 'a');
    expect(await store.read('k'), isNull);
  });
}
