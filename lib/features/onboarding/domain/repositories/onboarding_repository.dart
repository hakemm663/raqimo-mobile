import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/onboarding_steps.dart';

abstract interface class OnboardingRepository {
  Future<Either<Failure, OnboardingSteps>> getSteps();
  Future<Either<Failure, OnboardingSteps>> skipStep(String key);
}
