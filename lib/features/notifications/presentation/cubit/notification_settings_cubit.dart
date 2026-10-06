import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/usecases/notification_settings_usecases.dart';
import 'notification_settings_state.dart';

class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit(
    this._getSettings,
    this._updateMaster,
    this._updateType,
  ) : super(const NotificationSettingsInitial());

  final GetNotificationSettings _getSettings;
  final UpdateNotificationMaster _updateMaster;
  final UpdateNotificationType _updateType;

  Future<void> load() async {
    emit(const NotificationSettingsLoading());
    final result = await _getSettings(const NoParams());
    result.fold(
      (failure) => emit(NotificationSettingsError(_mapFailure(failure))),
      (settings) => emit(NotificationSettingsLoaded(settings)),
    );
  }

  Future<void> setMaster(bool enabled) async {
    final current = state;
    if (current is! NotificationSettingsLoaded) return;
    // Optimistic update
    emit(current.copyWith(
      settings: current.settings.copyWith(masterEnabled: enabled),
    ));
    final result =
        await _updateMaster(UpdateNotificationMasterParams(enabled: enabled));
    result.fold(
      (failure) => emit(current), // revert
      (_) {/* committed */},
    );
  }

  Future<void> setType(NotificationType type, bool enabled) async {
    final current = state;
    if (current is! NotificationSettingsLoaded) return;
    // Optimistic update
    final updated = Map<NotificationType, bool>.from(
        current.settings.typeToggles)..[type] = enabled;
    emit(current.copyWith(
      settings: current.settings.copyWith(typeToggles: updated),
    ));
    final result =
        await _updateType(UpdateNotificationTypeParams(type: type, enabled: enabled));
    result.fold(
      (failure) => emit(current), // revert
      (_) {/* committed */},
    );
  }

  String _mapFailure(Failure failure) => switch (failure) {
        ServerFailure() => 'Server error. Please try again later.',
        NetworkFailure() => 'No internet connection.',
        _ => 'Something went wrong.',
      };
}
