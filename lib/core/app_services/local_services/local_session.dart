import '../../utils/app_consts/storage_keys.dart';
import 'cache_helper.dart';
import 'cache_token.dart';
import 'secure_storage_service.dart';

/// The signed-in user's data kept on the device.
class LocalSession {
  const LocalSession._();

  /// Removes the token, every app-owned secure entry and the cached account
  /// flags. Used on logout; must never depend on a server response.
  static Future<void> clear() async {
    CacheTokenManger.userToken = null;
    await CacheTokenManger.clearUserToken();
    // Wipe any other app-owned secure entries, not just the bearer token.
    await SecureStorageService.instance.deleteAllData();

    await CacheHelper.clearUserData();
    for (final key in const [
      StorageKeys.isGuest,
      StorageKeys.email,
      StorageKeys.isActive,
      StorageKeys.requiresOtp,
      StorageKeys.fcmToken,
      StorageKeys.fcmTokenSynced,
    ]) {
      await CacheHelper.removeData(key: key);
    }
  }
}
