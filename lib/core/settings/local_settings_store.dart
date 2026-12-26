import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences for the handful of non-secret
/// flags the app needs before anything else initializes: theme mode,
/// locale, and whether onboarding has been seen. Deliberately not behind
/// a repository/use-case pair — this is app bootstrap plumbing, not a
/// feature.
class LocalSettingsStore {
  final SharedPreferences _prefs;
  const LocalSettingsStore(this._prefs);

  static const String _themeModeKey = 'settings.themeMode'; // 'light'|'dark'|'system'
  static const String _localeKey = 'settings.locale'; // 'en'|'ar'
  static const String _onboardingSeenKey = 'settings.onboardingSeen';
  static const String _rememberMeKey = 'settings.rememberMe';

  static const String _activeBusinessKey = 'session.activeBusinessId';

  /// Last business the user worked in; forgotten on sign-out.
  String? get activeBusinessId => _prefs.getString(_activeBusinessKey);
  Future<void> setActiveBusinessId(String? id) => id == null
      ? _prefs.remove(_activeBusinessKey)
      : _prefs.setString(_activeBusinessKey, id);

  // -- Notification settings --
  static const String _notifMasterKey = 'settings.notif.master';
  static const String _notifPrefix = 'settings.notif.type.';
  static const String _pushAskedKey = 'settings.notif.permissionAsked';

  /// Raqimo AI choices: model, effort, mode.
  String? get aiPrefs => _prefs.getString('settings.aiPrefs');
  Future<void> setAiPrefs(String value) => _prefs.setString('settings.aiPrefs', value);

  String? get themeMode => _prefs.getString(_themeModeKey);
  Future<void> setThemeMode(String value) => _prefs.setString(_themeModeKey, value);

  String? get locale => _prefs.getString(_localeKey);
  Future<void> setLocale(String value) => _prefs.setString(_localeKey, value);

  bool get onboardingSeen => _prefs.getBool(_onboardingSeenKey) ?? false;
  Future<void> setOnboardingSeen(bool value) => _prefs.setBool(_onboardingSeenKey, value);

  /// "Remember me" — when false, the persisted Supabase session is cleared on
  /// the next cold start so the user must sign in again. Defaults to true
  /// (stay signed in), matching standard mobile behaviour.
  bool get rememberMe => _prefs.getBool(_rememberMeKey) ?? true;
  Future<void> setRememberMe(bool value) => _prefs.setBool(_rememberMeKey, value);

  // -- Notification settings --

  /// Master push toggle. Defaults to true (opt-in). When false, the FCM token
  /// is unregistered from the backend and all per-type toggles are ignored.
  bool get notificationsEnabled => _prefs.getBool(_notifMasterKey) ?? true;
  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(_notifMasterKey, value);

  /// Per-type toggle keyed by the backend notification type string.
  /// Defaults to true (all types on) — matches the backend behaviour.
  bool getNotificationTypeEnabled(String type) =>
      _prefs.getBool('$_notifPrefix$type') ?? true;
  Future<void> setNotificationTypeEnabled(String type, bool value) =>
      _prefs.setBool('$_notifPrefix$type', value);

  /// Whether we have already shown the one-time "turn on alerts" sheet after
  /// sign-in. Keeps us from asking for OS permission on every launch.
  bool get pushPermissionAsked => _prefs.getBool(_pushAskedKey) ?? false;
  Future<void> setPushPermissionAsked(bool value) =>
      _prefs.setBool(_pushAskedKey, value);
}
