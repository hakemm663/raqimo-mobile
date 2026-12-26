import 'package:fpdart/fpdart.dart';
import '../../../../core/api/backend_api_client.dart';
import '../../../../core/error/api_failure.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_steps.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_remote_data_source.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._remote);
  final OnboardingRemoteDataSource _remote;

  @override
  Future<Either<Failure, OnboardingSteps>> getSteps() => _guard(_remote.getSteps);

  @override
  Future<Either<Failure, OnboardingSteps>> skipStep(String key) =>
      _guard(() => _remote.skipStep(key));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return right(await run());
    } on BackendApiException catch (e) {
      return left(failureFromApi(e));
    } catch (e) {
      return left(UnknownFailure(debugMessage: e.toString()));
    }
  }
}
