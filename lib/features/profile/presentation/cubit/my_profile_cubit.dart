import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/my_profile.dart';

sealed class MyProfileState {
  const MyProfileState();
}

class MyProfileLoading extends MyProfileState {
  const MyProfileLoading();
}

class MyProfileFailed extends MyProfileState {
  const MyProfileFailed(this.failure);
  final Failure failure;
}

class MyProfileReady extends MyProfileState {
  const MyProfileReady(this.profile,
      {this.saving = false, this.saved = false, this.saveError});
  final MyProfile profile;
  final bool saving;
  final bool saved;
  final Failure? saveError;
}

class MyProfileCubit extends Cubit<MyProfileState> {
  MyProfileCubit(this._get, this._update) : super(const MyProfileLoading());

  final GetMyProfile _get;
  final UpdateMyProfile _update;

  Future<void> load() async {
    emit(const MyProfileLoading());
    final result = await _get(const NoParams());
    if (isClosed) return;
    emit(result.fold(MyProfileFailed.new, MyProfileReady.new));
  }

  Future<void> save({required String name, required String phone}) async {
    final MyProfileState s = state;
    if (s is! MyProfileReady || s.saving) return;
    emit(MyProfileReady(s.profile, saving: true));
    final result = await _update((name: name, phone: phone));
    if (isClosed) return;
    emit(result.fold(
      (Failure f) => MyProfileReady(s.profile, saveError: f),
      (_) => MyProfileReady(
        MyProfile(
            name: name.trim(),
            phone: phone.trim(),
            email: s.profile.email,
            roles: s.profile.roles),
        saved: true,
      ),
    ));
  }
}
