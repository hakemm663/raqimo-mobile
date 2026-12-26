import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [LocalStorage] implementation backed by [FlutterSecureStorage].
///
/// Stores the Supabase session token in the OS keychain (iOS) / Android
/// Keystore (Android), keeping it off SharedPreferences (unencrypted plain
/// text on many devices). Drop-in replacement for the SDK's default
/// [SharedPreferencesLocalStorage].
///
/// Passed to [Supabase.initialize] via [FlutterAuthClientOptions.localStorage]
/// in `main.dart`. No secrets are ever logged.
class SecureSessionStorage extends LocalStorage {
  static const String _sessionKey = 'raqimo.supabase.session';

  const SecureSessionStorage();

  // One instance per call is cheap — FlutterSecureStorage itself is stateless.
  FlutterSecureStorage get _storage => const FlutterSecureStorage(
        // Raqimo 1 saved the session with this option. Version 10 needs it once, to
        // move the session to its new cipher.
        // ignore: deprecated_member_use
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      );

  @override
  Future<void> initialize() async {
    // No initialisation needed — FlutterSecureStorage is ready on first read.
  }

  @override
  Future<bool> hasAccessToken() async {
    final String? value = await _storage.read(key: _sessionKey);
    return value != null;
  }

  @override
  Future<String?> accessToken() => _storage.read(key: _sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _sessionKey, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _sessionKey);
}
