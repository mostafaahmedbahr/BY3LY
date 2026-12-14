import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_cache.dart';

/// Thin singleton over [FlutterSecureStorage] (Keychain / Keystore).
class SecureStorageService {
  SecureStorageService._();

  static final SecureStorageService instance = SecureStorageService._();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> writeData({required String key, required String value}) =>
      _secureStorage.write(key: key, value: value);

  Future<String?> readData({required String key}) =>
      _secureStorage.read(key: key);

  Future<void> deleteData({required String key}) =>
      _secureStorage.delete(key: key);

  /// Wipes the whole keystore and the [SecureCache] mirror with it.
  Future<void> deleteAllData() async {
    await _secureStorage.deleteAll();
    SecureCache.instance.clearInMemory();
  }
}
