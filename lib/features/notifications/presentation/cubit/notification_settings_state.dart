import '../../domain/entities/notification_settings.dart';

sealed class NotificationSettingsState {
  const NotificationSettingsState();
}

class NotificationSettingsInitial extends NotificationSettingsState {
  const NotificationSettingsInitial();
}

class NotificationSettingsLoading extends NotificationSettingsState {
  const NotificationSettingsLoading();
}

class NotificationSettingsLoaded extends NotificationSettingsState {
  const NotificationSettingsLoaded(this.settings);
  final NotificationSettings settings;

  NotificationSettingsLoaded copyWith({NotificationSettings? settings}) =>
      NotificationSettingsLoaded(settings ?? this.settings);
}

class NotificationSettingsError extends NotificationSettingsState {
  const NotificationSettingsError(this.message);
  final String message;
}
