import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_consts/storage_keys.dart';
import 'secure_cache.dart';

/// Key-value app cache. Sensitive keys ([SecureCache.sensitiveKeys]) are
/// routed to secure storage; everything else lives in [SharedPreferences].
class CacheHelper {
  static late SharedPreferences sharedPreferences;

  static Future<void> init() async {
    sharedPreferences = await SharedPreferences.getInstance();
    // Sensitive keys live in FlutterSecureStorage; migrate any plaintext
    // leftovers before the rest of the app starts reading them.
    await SecureCache.instance.load(sharedPreferences);
  }

  static Future<bool> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (SecureCache.isSensitive(key)) {
      await SecureCache.instance.set(key, value);
      return true;
    }
    if (value is String) return await sharedPreferences.setString(key, value);
    if (value is int) return await sharedPreferences.setInt(key, value);
    if (value is bool) return await sharedPreferences.setBool(key, value);
    if (value is double) return await sharedPreferences.setDouble(key, value);
    if (value is List<String>) {
      return await sharedPreferences.setStringList(key, value);
    }
    throw ArgumentError.value(value, 'value', 'Unsupported cache type');
  }

  static dynamic getData({required String key}) {
    if (SecureCache.isSensitive(key)) {
      return SecureCache.instance.get(key);
    }
    return sharedPreferences.get(key);
  }

  static Future<bool> removeData({required String key}) async {
    if (SecureCache.isSensitive(key)) {
      await SecureCache.instance.remove(key);
      return true;
    }
    return await sharedPreferences.remove(key);
  }

  static Future<void> clearUserData() async {
    await removeData(key: StorageKeys.otp);
    // Legacy plaintext token copy — removed on every session cleanup.
    await removeData(key: StorageKeys.userToken);
    // Email, phone, ids, FCM token and auth flags live in secure storage.
    await SecureCache.instance.clear();
  }
}
