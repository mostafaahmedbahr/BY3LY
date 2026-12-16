import 'dart:async';

import '../../extensions/log.dart';
import '../../utils/app_consts/storage_keys.dart';
import '../../utils/log_redactor.dart';
import 'cache_helper.dart';
import 'cache_token.dart';
import 'secure_cache.dart';
import 'secure_storage_service.dart';

/// The only way to end a session on this device.
///
/// Every logout path (logout button, 401 from the API, delete account,
/// password change, a guest leaving to log in) calls [logout]. Navigation
/// and toasts stay with the caller; this class only owns the session data
/// and tells listeners (such as `AuthCubit` and `SessionWatcher`) that the
/// user is logged out. It imports no UI code.
class SessionManager {
  const SessionManager._();

  static final StreamController<void> _loggedOut =
      StreamController<void>.broadcast(sync: true);

  /// Fires synchronously at the start of every [logout], after the
  /// in-memory session is gone and before storage is wiped.
  static Stream<void> get loggedOut => _loggedOut.stream;

  static Future<void>? _wiping;

  /// Ends the session. Never throws and never depends on a server response.
  ///
  /// The in-memory token and account flags are cleared synchronously, so
  /// code that runs right after this call (even without `await`) already
  /// sees a logged-out user. The returned future completes once the token,
  /// the secure storage and the cached account data are deleted. Calls made
  /// while a wipe is running share it.
  static Future<void> logout() {
    CacheTokenManger.userToken = null;
    SecureCache.instance.clearInMemory();
    _loggedOut.add(null);

    return _wiping ??= _wipeStorage().whenComplete(() => _wiping = null);
  }

  static Future<void> _wipeStorage() async {
    await _step('token', CacheTokenManger.clearUserToken);
    // Every app-owned secure entry, not just the bearer token.
    await _step('secure storage', SecureStorageService.instance.deleteAllData);
    await _step('cached user data', CacheHelper.clearUserData);
    for (final key in const [
      StorageKeys.isGuest,
      StorageKeys.email,
      StorageKeys.isActive,
      StorageKeys.requiresOtp,
      StorageKeys.fcmToken,
      StorageKeys.fcmTokenSynced,
    ]) {
      await _step(key, () => CacheHelper.removeData(key: key));
    }
  }

  /// One failing step must not leave the rest of the session behind.
  static Future<void> _step(String what, Future<Object?> Function() run) async {
    try {
      await run();
    } catch (e) {
      logError(
        'SessionManager: could not clear $what — ${redact(e.toString())}',
      );
    }
  }
}
