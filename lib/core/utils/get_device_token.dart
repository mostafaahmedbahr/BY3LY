import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../app_services/local_services/cache_helper.dart';
import '../extensions/log.dart';
import '../notifications/device_token_sync.dart';
import 'app_consts/storage_keys.dart';
import 'log_redactor.dart';

/// Asks for push permission, caches the FCM token and syncs it with the
/// backend. Never throws: push is optional, so failures are only logged.
Future<void> getDeviceToken() async {
  try {
    final FirebaseMessaging messaging = FirebaseMessaging.instance;

    final NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    final status = settings.authorizationStatus;
    if (status != AuthorizationStatus.authorized &&
        status != AuthorizationStatus.provisional) {
      logWarning('Notification permission denied');
      return;
    }

    if (Platform.isIOS) {
      // FCM cannot issue a token until APNs has delivered its own.
      final String? apnsToken = await _retry(
        messaging.getAPNSToken,
        attempts: 5,
        delay: const Duration(seconds: 1),
      );
      if (apnsToken == null) logWarning('APNS token not available yet');
    }

    final String? fcmToken = await _retry(
      messaging.getToken,
      attempts: Platform.isIOS ? 5 : 3,
      delay: Duration(seconds: Platform.isIOS ? 2 : 1),
    );
    if (fcmToken == null) {
      logError('Failed to get the FCM token');
    } else {
      logSuccess('FCM token: ${maskSecret(fcmToken)}');
      await CacheHelper.saveData(key: StorageKeys.fcmToken, value: fcmToken);
    }

    await DeviceTokenSync.sync();
  } catch (e) {
    logError('Error getting device token: $e');
  }
}

/// Calls [read] until it returns a non-empty value, waiting [delay] between
/// attempts. Returns null when every attempt fails.
Future<String?> _retry(
  Future<String?> Function() read, {
  required int attempts,
  required Duration delay,
}) async {
  for (var attempt = 1; attempt <= attempts; attempt++) {
    try {
      final String? value = await read();
      if (value != null && value.isNotEmpty) return value;
    } catch (e) {
      logWarning('Token attempt $attempt/$attempts failed: $e');
    }
    if (attempt < attempts) await Future<void>.delayed(delay);
  }
  return null;
}
