import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../extensions/log.dart';
import '../../utils/app_consts/storage_keys.dart';

/// Account data store backed by [FlutterSecureStorage].
///
/// `SharedPreferences` is an unencrypted XML/plist file and is included in
/// Android backups, so email, the FCM registration token and auth-state flags
/// must never be written there. The secure store is asynchronous while a lot
/// of UI code reads these values synchronously, therefore every value is also
/// mirrored in memory after [load] — the same pattern used by
/// `CacheTokenManger` for the bearer token.
class SecureCache {
  SecureCache._();

  static final SecureCache instance = SecureCache._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Keys that must never be persisted as plaintext SharedPreferences.
  static const Set<String> sensitiveKeys = <String>{
    StorageKeys.email,
    StorageKeys.userEmail,
    StorageKeys.userId,
    StorageKeys.userPhone,
    StorageKeys.isGuest,
    StorageKeys.isActive,
    StorageKeys.requiresOtp,
    StorageKeys.fcmToken,
    StorageKeys.fcmTokenSynced,
  };

  /// Secure storage is string-only; these keys are stored as 'true'/'false'.
  static const Set<String> _boolKeys = <String>{
    StorageKeys.isGuest,
    StorageKeys.isActive,
    StorageKeys.requiresOtp,
  };

  final Map<String, dynamic> _values = <String, dynamic>{};

  static bool isSensitive(String key) => sensitiveKeys.contains(key);

  /// Loads secure values, then moves any plaintext copy left by an older build
  /// into secure storage and deletes the plaintext. Safe to call repeatedly.
  Future<void> load(SharedPreferences prefs) async {
    // A reload must reflect the store as it is now, not values mirrored by a
    // previous session (or a previous test with a different storage mock).
    _values.clear();
    for (final String key in sensitiveKeys) {
      dynamic stored;
      try {
        stored = _decode(key, await _storage.read(key: key));
      } catch (e) {
        // Locked keychain, or a unit test without a secure-channel mock.
        logWarning('SecureCache: could not read "$key" — $e');
      }
      if (stored != null) _values[key] = stored;

      final Object? legacy = prefs.get(key);
      if (legacy == null) continue;

      // A value already restored from secure storage is newer, so keep it.
      if (!_values.containsKey(key)) _values[key] = legacy;
      await _persist(key, _values[key]);
      // Always remove the plaintext copy, even if persistence failed.
      try {
        await prefs.remove(key);
      } catch (e) {
        logWarning('SecureCache: could not remove legacy "$key" — $e');
      }
    }
  }

  /// Synchronous read from the in-memory mirror (populated by [load]).
  dynamic get(String key) => _values[key];

  /// Mirrors [value] immediately and persists it to secure storage.
  Future<void> set(String key, dynamic value) async {
    if (value == null) {
      await remove(key);
      return;
    }
    _values[key] = value;
    await _persist(key, value);
  }

  Future<void> remove(String key) async {
    _values.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (e) {
      logWarning('SecureCache: could not delete "$key" — $e');
    }
  }

  /// Wipes every sensitive value from both the mirror and secure storage.
  Future<void> clear() async {
    for (final String key in sensitiveKeys) {
      await remove(key);
    }
  }

  /// Call when the keystore was wiped elsewhere (logout / first run) so the
  /// mirror cannot resurrect stale values on the next synchronous read.
  void clearInMemory() => _values.clear();

  Future<void> _persist(String key, dynamic value) async {
    try {
      await _storage.write(key: key, value: _encode(key, value));
    } catch (e) {
      logWarning('SecureCache: could not persist "$key" — $e');
    }
  }

  static String _encode(String key, dynamic value) {
    if (_boolKeys.contains(key)) return value == true ? 'true' : 'false';
    return value.toString();
  }

  static dynamic _decode(String key, String? raw) {
    if (raw == null) return null;
    if (_boolKeys.contains(key)) return raw == 'true';
    return raw;
  }
}
