import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/cache/snapshot_store.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_data_source.dart';
import '../models/home_summary_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remote;
  final SnapshotStore _snapshots;
  const HomeRepositoryImpl(this._remote, this._snapshots);

  /// One saved copy per preset and one for a range: a new day replaces the old
  /// one instead of adding a file. [_range] says which days it holds.
  static String _key(String period, DateTime? from, DateTime? to) =>
      from != null && to != null ? 'home.summary.range' : 'home.summary.$period';

  static String _range(DateTime? from, DateTime? to) =>
      from != null && to != null ? '${from.toIso8601String()}/${to.toIso8601String()}' : '';

  @override
  Future<Either<Failure, HomeSummary>> getSummary({String period = 'month', DateTime? from, DateTime? to}) async {
    final SnapshotScope scope = _snapshots.scope;
    try {
      final HomeSummaryModel model = await _remote.getSummary(period: period, from: from, to: to);
      // Save the entity's JSON so a later cold start can show it at once.
      await _snapshots.write(
        _key(period, from, to),
        <String, dynamic>{'range': _range(from, to), 'summary': model.toJson()},
        scope: scope,
      );
      return right(model);
    } on BackendApiException catch (e) {
      return left(
        e.isNetwork
            ? NetworkFailure(debugMessage: e.message)
            : ServerFailure(debugMessage: e.message),
      );
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }

  @override
  Future<HomeSummary?> cachedSummary({String period = 'month', DateTime? from, DateTime? to}) async {
    final Object? json = await _snapshots.read(_key(period, from, to));
    if (json is Map<String, dynamic> && json['range'] == _range(from, to)) {
      try {
        return HomeSummaryModel.fromJson(json['summary'] as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
