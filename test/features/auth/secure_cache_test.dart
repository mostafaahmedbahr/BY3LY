import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  late Map<String, Object?> secureValues;

  setUp(() async {
    secureValues = <String, Object?>{};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, (call) async {
          String keyOf(dynamic args) => args is String
              ? args
              : (args as Map<dynamic, dynamic>)['key'] as String;

          switch (call.method) {
            case 'read':
              return secureValues[keyOf(call.arguments)];
            case 'write':
              final args = call.arguments as Map<dynamic, dynamic>;
              secureValues[keyOf(args)] = args['value'] as String;
              return null;
            case 'delete':
              secureValues.remove(keyOf(call.arguments));
              return null;
            case 'deleteAll':
              secureValues.clear();
              return null;
            default:
              return null;
          }
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, null);
  });

  test(
    'account data is written to secure storage, not SharedPreferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();

      await CacheHelper.saveData(key: StorageKeys.email, value: 'a@b.com');
      await CacheHelper.saveData(key: StorageKeys.fcmToken, value: 'fcm-123');
      await CacheHelper.saveData(key: StorageKeys.isGuest, value: true);

      expect(secureValues[StorageKeys.email], 'a@b.com');
      expect(secureValues[StorageKeys.fcmToken], 'fcm-123');
      expect(secureValues[StorageKeys.isGuest], 'true');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.get(StorageKeys.email), isNull);
      expect(prefs.get(StorageKeys.fcmToken), isNull);
      expect(prefs.get(StorageKeys.isGuest), isNull);

      // Synchronous reads still work through the in-memory mirror.
      expect(CacheHelper.getData(key: StorageKeys.email), 'a@b.com');
      expect(CacheHelper.getData(key: StorageKeys.isGuest), isTrue);
    },
  );

  test('legacy plaintext values are migrated and removed', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.email: 'old@b.com',
      StorageKeys.fcmToken: 'old-fcm',
      StorageKeys.isGuest: true,
      StorageKeys.isActive: false,
    });
    await CacheHelper.init();

    expect(CacheHelper.getData(key: StorageKeys.email), 'old@b.com');
    expect(CacheHelper.getData(key: StorageKeys.fcmToken), 'old-fcm');
    expect(CacheHelper.getData(key: StorageKeys.isGuest), isTrue);
    expect(CacheHelper.getData(key: StorageKeys.isActive), isFalse);
    expect(secureValues[StorageKeys.email], 'old@b.com');
    expect(secureValues[StorageKeys.isGuest], 'true');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.get(StorageKeys.email), isNull);
    expect(prefs.get(StorageKeys.fcmToken), isNull);
    expect(prefs.get(StorageKeys.isGuest), isNull);
    expect(prefs.get(StorageKeys.isActive), isNull);
  });

  test('clearUserData wipes secure values and the mirror', () async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    await CacheHelper.saveData(key: StorageKeys.email, value: 'a@b.com');
    await CacheHelper.saveData(
      key: StorageKeys.fcmTokenSynced,
      value: 'fcm-synced',
    );

    await CacheHelper.clearUserData();

    expect(secureValues, isEmpty);
    expect(CacheHelper.getData(key: StorageKeys.email), isNull);
    expect(CacheHelper.getData(key: StorageKeys.fcmTokenSynced), isNull);
  });

  test('non-sensitive preferences stay in SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();

    await CacheHelper.saveData(key: StorageKeys.language, value: 'ar');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.get(StorageKeys.language), 'ar');
    expect(secureValues.containsKey(StorageKeys.language), isFalse);
    expect(CacheHelper.getData(key: StorageKeys.language), 'ar');
  });
}
