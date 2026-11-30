import 'package:shared_preferences/shared_preferences.dart';

import 'secure_cache.dart';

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
    return await sharedPreferences.setStringList(key, value);
  }

  static dynamic getData({required String key}) {
    if (SecureCache.isSensitive(key)) {
      return SecureCache.instance.get(key);
    }
    return sharedPreferences.get(key);
  }

  static dynamic getListOFData({required String key}) {
    return sharedPreferences.getStringList(key);
  }

  static Future<bool> removeData({required String key}) async {
    if (SecureCache.isSensitive(key)) {
      await SecureCache.instance.remove(key);
      return true;
    }
    return await sharedPreferences.remove(key);
  }

  static Future<void> clearUserData() async {
    await removeData(key: "otp");
    await removeData(key: "userEmail");
    await removeData(key: "userId");
    await removeData(key: "userPhone");
    // Legacy plaintext token copy — removed on every session cleanup.
    await removeData(key: "userToken");
    // Email, FCM token and auth flags are no longer in SharedPreferences.
    await SecureCache.instance.clear();
  }
}
