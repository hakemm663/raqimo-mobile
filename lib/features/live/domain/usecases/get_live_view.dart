import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/live_view.dart';
import '../repositories/live_repository.dart';

class GetLiveView implements UseCase<LiveView, NoParams> {
  const GetLiveView(this._repo);
  final LiveRepository _repo;

  @override
  Future<Either<Failure, LiveView>> call(NoParams params) => _repo.now();
}
