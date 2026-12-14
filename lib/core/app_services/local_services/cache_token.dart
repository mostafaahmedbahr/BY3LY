import 'secure_storage_service.dart';

/// Owns the bearer token: kept in [SecureStorageService] and mirrored in
/// memory so request interceptors can read it synchronously.
class CacheTokenManger {
  const CacheTokenManger._();

  /// Secure-storage key of the bearer token.
  static const String storageKey = 'userToken';

  /// In-memory copy; null when logged out.
  static String? userToken;

  static Future<void> saveUserToken(String token) async {
    userToken = token;
    await SecureStorageService.instance.writeData(
      key: storageKey,
      value: token,
    );
  }

  static Future<String?> getUserToken() async {
    if (userToken != null) return userToken;
    userToken = await SecureStorageService.instance.readData(key: storageKey);
    return userToken;
  }

  static Future<void> clearUserToken() async {
    userToken = null;
    await SecureStorageService.instance.deleteData(key: storageKey);
  }
}
