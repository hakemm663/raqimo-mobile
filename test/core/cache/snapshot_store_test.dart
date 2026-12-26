import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';

void main() {
  late Directory tmp;
  late SnapshotStore store;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('snap_test');
    store = SnapshotStore(baseOverride: tmp);
  });
  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('writes then reads back the saved copy for a scope', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    await store.write('home.summary.month', <String, dynamic>{'net_cash': 42850});
    final Object? read = await store.read('home.summary.month');
    expect(read, <String, dynamic>{'net_cash': 42850});
  });

  test('returns null when there is no saved copy', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    expect(await store.read('missing'), isNull);
  });

  test('one business never sees another business copy', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    await store.write('k', <String, dynamic>{'v': 1});
    store.setScope(userId: 'u1', businessId: 'b2');
    expect(await store.read('k'), isNull);
    store.setScope(userId: 'u1', businessId: 'b1');
    expect(await store.read('k'), <String, dynamic>{'v': 1});
  });

  test('one user never sees another user copy', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    await store.write('k', <String, dynamic>{'v': 1});
    store.setScope(userId: 'u2', businessId: 'b1');
    expect(await store.read('k'), isNull);
  });

  test('reads nothing before a scope is set', () async {
    expect(await store.read('k'), isNull);
  });

  test('clear() deletes every saved copy and forgets the scope', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    await store.write('k', <String, dynamic>{'v': 1});
    await store.clear();
    // Scope is dropped — a read without re-scoping sees nothing.
    expect(await store.read('k'), isNull);
    // Even re-scoping to the same user/business finds nothing on disk.
    store.setScope(userId: 'u1', businessId: 'b1');
    expect(await store.read('k'), isNull);
  });
}
