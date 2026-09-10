import '../../domain/entities/app_user.dart';

/// Session state only — this is what the router's redirect logic reads.
/// Per-form submission state (loading/error while typing a password)
/// lives in each page's own cubit (SignInCubit etc.), not here.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class Authenticated extends AuthState {
  final AppUser user;
  const Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}
