import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/onboarding_steps.dart';
import '../../domain/usecases/onboarding_usecases.dart';

/// State for the guided first-steps checklist. loading / loaded / done (fully
/// onboarded — nothing left) / offline / error are distinct (spec §3).
sealed class OnboardingState {
  const OnboardingState();
}

class OnboardingLoading extends OnboardingState {
  const OnboardingLoading();
}

class OnboardingLoaded extends OnboardingState {
  const OnboardingLoaded(this.steps);
  final OnboardingSteps steps;
}

/// Fully onboarded — the checklist is complete. The "empty" of this feature.
class OnboardingDone extends OnboardingState {
  const OnboardingDone(this.steps);
  final OnboardingSteps steps;
}

class OnboardingOffline extends OnboardingState {
  const OnboardingOffline();
}

class OnboardingError extends OnboardingState {
  const OnboardingError(this.message);
  final String message;
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._getSteps, this._skipStep) : super(const OnboardingLoading());

  final GetOnboardingSteps _getSteps;
  final SkipOnboardingStep _skipStep;

  Future<void> load() async {
    if (state is! OnboardingLoaded) emit(const OnboardingLoading());
    _emitResult(await _getSteps(const NoParams()));
  }

  /// Hide a step the owner chose to skip; the checklist re-reads itself.
  Future<void> skip(String key) async => _emitResult(await _skipStep(key));

  Future<void> refresh() => load();

  void _emitResult(Either<Failure, OnboardingSteps> result) {
    if (isClosed) return;
    result.fold(
      (Failure f) => emit(switch (f) {
        NetworkFailure() => const OnboardingOffline(),
        _ => OnboardingError(mapFailureToMessage(f, fallback: 'Could not load your setup steps.')),
      }),
      (OnboardingSteps s) =>
          emit(s.isFullyOnboarded ? OnboardingDone(s) : OnboardingLoaded(s)),
    );
  }
}
