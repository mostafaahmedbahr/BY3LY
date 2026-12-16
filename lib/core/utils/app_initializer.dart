import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/log_redactor.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import '../app_services/local_services/secure_storage_service.dart';
import 'app_consts/storage_keys.dart';
import 'bloc_observer.dart';
import 'get_device_token.dart';
import 'token_migration.dart';

/// Everything that must be ready before `runApp`, in dependency order.
class AppInitializer {
  const AppInitializer._();

  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );

    await CacheHelper.init();

    // Move any legacy plaintext token into secure storage before the
    // first-run cleanup below runs.
    await TokenMigration.migrateLegacyToken();
    await _clearKeychainOnFirstRun();

    final String? token = await CacheTokenManger.getUserToken();
    logSuccess('Retrieved token: ${maskSecret(token)}');

    await EasyLocalization.ensureInitialized();

    // Dependency injection (restores cached certificate pins first).
    await setup();

    // Push permission prompts, token retries and the pin refresh must never
    // delay the splash, so they run after the first frame. Both swallow their
    // own failures (offline / backend not deployed yet).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(getDeviceToken());
      unawaited(getIt<ApiService>().refreshCertificatePins());
    });

    Bloc.observer = SimpleBlocObserver();
  }

  /// The iOS Keychain survives an uninstall, so a reinstall would otherwise
  /// resurrect the previous user's session.
  static Future<void> _clearKeychainOnFirstRun() async {
    final bool isFirstRun =
        CacheHelper.getData(key: StorageKeys.firstRun) ?? true;
    if (!isFirstRun) return;

    await SecureStorageService.instance.deleteAllData();
    await CacheHelper.clearUserData();
    await CacheHelper.saveData(key: StorageKeys.firstRun, value: false);
    logWarning('First run: cleared secure storage and cached user data');
  }
}
