import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'core/deep_links/deep_link_handler.dart';
import 'core/notifications/app_notifications.dart';
import 'core/routing/session_watcher.dart';
import 'core/utils/app_initializer.dart';
import 'features/forceUpdate/presentation/views/force_update_watcher.dart';
import 'lang/codegen_loader.g.dart';
import 'package:flutter/material.dart';
import 'my_app.dart';

void main() async {
  // An uncaught error before runApp leaves the user stuck on the native splash,
  // which is a real crash. After startup, uncaught errors are logged but the
  // app keeps running, so they are reported as non-fatal.
  var startupComplete = false;

  runZonedGuarded(
    () async {
      await AppInitializer.init();
      // Reacts to logouts and revoked tokens (tab reset, toast, login).
      SessionWatcher.start();

      // 🔹 Firebase Crashlytics: Flutter framework errors (build/layout/paint)
      // show an error widget but do not terminate the app → non-fatal.
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

      // 🔹 Firebase Crashlytics: uncaught async errors outside the framework
      // are swallowed (return true) and the app keeps running → non-fatal.
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack);
        return true;
      };

      // Must be registered before runApp so data-only messages are handled even
      // when the app is terminated.
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      // Foreground display, tap handling, iOS presentation and token syncing.
      await AppNotifications.initialize();
      // Opens by3li.com/ad/<id> links (including the one that launched the app).
      DeepLinkHandler.start();
      runApp(
        EasyLocalization(
          startLocale: const Locale('ar', ""),
          supportedLocales: const [Locale('ar', ""), Locale('en', "")],
          path: 'assets/lang',
          saveLocale: true,
          fallbackLocale: const Locale('en', ""),
          useOnlyLangCode: true,
          assetLoader: const CodegenLoader(),
          child: const MyApp(),
        ),
      );

      // Re-check the required app version every time the app is reopened.
      ForceUpdateWatcher.start();

      // Handle a notification tap that launched the app from a terminated state.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppNotifications.handleInitialMessage();
      });

      startupComplete = true;
    },
    (error, stack) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        fatal: !startupComplete,
      );
    },
  );
}
