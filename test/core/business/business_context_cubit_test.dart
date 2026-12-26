import 'dart:async';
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
  int gets = 0;
  final List<String> created = <String>[];

  @override
  Future<Either<Failure, List<BusinessSummary>>> getBusinesses() {
    gets++;
    return onGet();
  }

  @override
  Future<Either<Failure, BusinessSummary>> createBusiness(
      {required String name}) async {
    created.add(name);
    return right(_biz('new', name));
  }
}

BusinessSummary _biz(String id, String name) =>
    BusinessSummary.fromJson(<String, dynamic>{'id': id, 'name': name});

void main() {
  late _FakeRepo repo;
  late LocalSettingsStore store;
  late BusinessContextCubit cubit;
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    store = LocalSettingsStore(await SharedPreferences.getInstance());
    repo = _FakeRepo();
    tmp = await Directory.systemTemp.createTemp('biz_ctx_cache');
    cubit = BusinessContextCubit(GetBusinesses(repo), CreateBusiness(repo), store,
        SnapshotStore(baseOverride: tmp));
  });
  tearDown(() async {
    await cubit.close();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  final List<BusinessSummary> two = <BusinessSummary>[
    _biz('a', 'A'),
    _biz('b', 'B')
  ];

  test('opens the last chosen business', () async {
    await store.setActiveBusinessId('b');
    repo.onGet = () async => right(two);
    await cubit.load(userId: 'u1');
    expect(cubit.businessId, 'b');
  });

  test('falls back to the first business when the saved one is gone', () async {
    await store.setActiveBusinessId('gone');
    repo.onGet = () async => right(two);
    await cubit.load(userId: 'u1');
    expect(cubit.businessId, 'a');
  });

  test('a failed load is an error, and retry recovers', () async {
    repo.onGet = () async => left(const NetworkFailure());
    await cubit.load(userId: 'u1');
    expect(cubit.state, isA<BusinessContextError>());
    repo.onGet = () async => right(two);
    await cubit.load(userId: 'u1');
    expect(cubit.state, isA<BusinessContextLoaded>());
  });

  test('no business never creates one silently', () async {
    await cubit.load(userId: 'u1');
    expect(cubit.state, isA<BusinessContextEmpty>());
    expect(repo.created, isEmpty);
  });

  test('createFirst makes the named business active', () async {
    await cubit.load(userId: 'u1');
    expect(await cubit.createFirst('  Nour Store '), isNull);
    expect(repo.created, <String>['Nour Store']);
    expect(cubit.businessId, 'new');
  });

  test('a token refresh for the same user does not reload', () async {
    repo.onGet = () async => right(two);
    await cubit.load(userId: 'u1');
    await cubit.load(userId: 'u1');
    expect(repo.gets, 1);
  });

  test('a response that lands after sign-out is ignored', () async {
    final Completer<Either<Failure, List<BusinessSummary>>> slow =
        Completer<Either<Failure, List<BusinessSummary>>>();
    repo.onGet = () => slow.future;
    final Future<void> loading = cubit.load(userId: 'u1');
    await cubit.reset();
    slow.complete(right(two));
    await loading;
    expect(cubit.state, isA<BusinessContextInitial>());
  });

  test('sign-out forgets the saved business', () async {
    repo.onGet = () async => right(two);
    await cubit.load(userId: 'u1');
    await cubit.switchTo(two.last);
    expect(store.activeBusinessId, 'b');
    await cubit.reset();
    expect(store.activeBusinessId, isNull);
  });
}
