import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/api/backend_api_client.dart';
import 'package:raqimo/core/cache/snapshot_store.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/home/data/datasources/home_remote_data_source.dart';
import 'package:raqimo/features/home/data/models/home_summary_model.dart';
import 'package:raqimo/features/home/data/repositories/home_repository_impl.dart';
import 'package:raqimo/features/home/domain/entities/home_summary.dart';

class _FakeRemote implements HomeRemoteDataSource {
  _FakeRemote(this.model);
  HomeSummaryModel model;
  bool throwNetwork = false;
  int calls = 0;

  @override
  Future<HomeSummaryModel> getSummary({String period = 'month', DateTime? from, DateTime? to}) async {
    calls++;
    if (throwNetwork) throw const BackendApiException(0, 'offline', isNetwork: true);
    return model;
  }
}

HomeSummaryModel _model(double netCash) => HomeSummaryModel(
      netProfit: netCash,
      revenue: 100,
      collected: 90,
      expenses: 50,
      outstanding: 10,
      outstandingInvoiceCount: 1,
      currencyCode: 'EGP',
    );

void main() {
  late Directory tmp;
  late SnapshotStore store;
  late _FakeRemote remote;
  late HomeRepositoryImpl repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('home_cache');
    store = SnapshotStore(baseOverride: tmp);
    remote = _FakeRemote(_model(42850));
    repo = HomeRepositoryImpl(remote, store);
  });
  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('a successful getSummary is saved and read back by cachedSummary', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    expect(await repo.cachedSummary(period: 'month'), isNull);

    final Either<Failure, HomeSummary> res = await repo.getSummary(period: 'month');
    expect(res.isRight(), isTrue);

    final HomeSummary? cached = await repo.cachedSummary(period: 'month');
    expect(cached, isNotNull);
    expect(cached!.netProfit, 42850);
  });

  test('the saved summary is per-business', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    await repo.getSummary(period: 'month');
    store.setScope(userId: 'u1', businessId: 'b2');
    expect(await repo.cachedSummary(period: 'month'), isNull);
  });

  test('a network failure still returns a Failure (the cubit keeps the copy)', () async {
    store.setScope(userId: 'u1', businessId: 'b1');
    remote.throwNetwork = true;
    final Either<Failure, HomeSummary> res = await repo.getSummary(period: 'month');
    expect(res.isLeft(), isTrue);
    res.match((Failure f) => expect(f, isA<NetworkFailure>()), (_) => fail('expected failure'));
  });
}
