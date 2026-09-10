import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Not a [UseCase] (that base class is request/response, not streaming) —
/// this is a thin named wrapper so the cubit still depends on an
/// abstraction rather than the repository's full surface.
class WatchAuthState {
  final AuthRepository _repository;
  const WatchAuthState(this._repository);

  Stream<AppUser?> call() => _repository.watchAuthState();
}
