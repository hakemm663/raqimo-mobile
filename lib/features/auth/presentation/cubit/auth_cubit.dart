import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'auth_state.dart';

/// Root-level session cubit — provided once above the router (see
/// app_router.dart / main.dart), not per-page. The router's redirect
/// callback reads [state] directly and re-evaluates on every emission
/// via GoRouterRefreshStream.
class AuthCubit extends Cubit<AuthState> {
  final SignOut _signOut;
  late final StreamSubscription<AppUser?> _subscription;

  /// True while the user is inside the forgot-password flow. Verifying the
  /// recovery OTP establishes a real (recovery) session, which would
  /// otherwise make the router redirect to /home before the new password is
  /// set. The router honours this flag to keep the user on the OTP / reset
  /// screens until they finish (or leave). Read live by the router redirect;
  /// not part of [state], so toggling it never emits.
  bool inPasswordRecovery = false;

  AuthCubit(WatchAuthState watchAuthState, this._signOut) : super(const AuthInitial()) {
    _subscription = watchAuthState().listen((AppUser? user) {
      emit(user == null ? const Unauthenticated() : Authenticated(user));
    });
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    // No manual emit here — signing out fires onAuthStateChange, which
    // the subscription above turns into Unauthenticated on its own.
  }

  @override
  Future<void> close() {
    unawaited(_subscription.cancel());
    return super.close();
  }
}
