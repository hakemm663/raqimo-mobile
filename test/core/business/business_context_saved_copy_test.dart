import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/business/business_context.dart';
import 'package:raqimo/core/business/domain/repositories/business_repository.dart';
import 'package:raqimo/core/business/domain/usecases/create_business.dart';
import 'package:raqimo/core/business/domain/usecases/get_businesses.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/settings/local_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRepo implements BusinessRepository {
  Future<Either<Failure, List<BusinessSummary>>> Function() onGet =
      () async => right(<BusinessSummary>[]);

  @override
  Future<Either<Failure, List<BusinessSummary>>> getBusinesses() => onGet();

  @override
  Future<Either<Failure, BusinessSummary>> createBusiness({required String name}) async =>
      right(_biz('new', name));
}

BusinessSummary _biz(String id, String name) =>
    BusinessSummary.fromJson(<String, dynamic>{'id': id, 'name': name});

BusinessContextCubit _cubit(SnapshotStore store, LocalSettingsStore settings, _FakeRepo repo) =>
    BusinessContextCubit(GetBusinesses(repo), CreateBusiness(repo), settings, store);

void main() {
  late Directory tmp;
  late SnapshotStore store;
  late LocalSettingsStore settings;

  final List<BusinessSummary> two = <BusinessSummary>[_biz('a', 'A'), _biz('b', 'B')];

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('biz_cache');
    store = SnapshotStore(baseOverride: tmp);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    settings = LocalSettingsStore(await SharedPreferences.getInstance());
  });
  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('a returning user reaches the saved list even if the refresh is offline', () async {
    // First run saves the list.
    final _FakeRepo r1 = _FakeRepo()..onGet = () async => right(two);
    final BusinessContextCubit c1 = _cubit(store, settings, r1);
    await c1.load(userId: 'u1');
    expect(c1.businessId, 'a');
    await c1.close();

    // Second cold start: network is down, but the saved list is shown.
    final _FakeRepo r2 = _FakeRepo()..onGet = () async => left(const NetworkFailure());
    final BusinessContextCubit c2 = _cubit(store, settings, r2);
    await c2.load(userId: 'u1');
    expect(c2.state, isA<BusinessContextLoaded>());
    expect(c2.businessId, 'a');
    await c2.close();
  });

  test('sign-out clears the copy so another user never sees it', () async {
    final _FakeRepo r1 = _FakeRepo()..onGet = () async => right(two);
    final BusinessContextCubit c1 = _cubit(store, settings, r1);
    await c1.load(userId: 'u1');
    await c1.reset(); // sign-out wipes every saved copy
    await c1.close();

    // A different user, offline: no saved list to borrow → an error, not u1's data.
    final _FakeRepo r2 = _FakeRepo()..onGet = () async => left(const NetworkFailure());
    final BusinessContextCubit c2 = _cubit(store, settings, r2);
    await c2.load(userId: 'u2');
    expect(c2.state, isA<BusinessContextError>());
    await c2.close();
  });

  test('the quiet refresh corrects access when a business is gone', () async {
    final _FakeRepo r1 = _FakeRepo()..onGet = () async => right(two);
    final BusinessContextCubit c1 = _cubit(store, settings, r1);
    await c1.load(userId: 'u1');
    await c1.close();

    // Saved list has A+B; the server now returns only B — the refresh reconciles.
    final _FakeRepo r2 = _FakeRepo()..onGet = () async => right(<BusinessSummary>[_biz('b', 'B')]);
    final BusinessContextCubit c2 = _cubit(store, settings, r2);
    await c2.load(userId: 'u1');
    final BusinessContextState s = c2.state;
    expect(s, isA<BusinessContextLoaded>());
    expect((s as BusinessContextLoaded).allBusinesses.map((BusinessSummary b) => b.id), <String>['b']);
    await c2.close();
  });
}
