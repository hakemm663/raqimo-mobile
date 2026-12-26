import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_steps.dart';
import '../repositories/onboarding_repository.dart';

class GetOnboardingSteps implements UseCase<OnboardingSteps, NoParams> {
  const GetOnboardingSteps(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingSteps>> call(NoParams _) => _repository.getSteps();
}

class SkipOnboardingStep implements UseCase<OnboardingSteps, String> {
  const SkipOnboardingStep(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingSteps>> call(String key) => _repository.skipStep(key);
}
