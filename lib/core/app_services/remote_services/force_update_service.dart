import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Result of the startup version check.
class ForceUpdateResult {
  const ForceUpdateResult({required this.isRequired, this.storeUrl});

  /// No update needed (or the check could not run): continue normally.
  static const none = ForceUpdateResult(isRequired: false);

  final bool isRequired;
  final String? storeUrl;
}

/// Blocks outdated builds using Firebase Remote Config.
///
/// Remote Config keys (all strings, set from the Firebase console):
/// * `min_version_android` / `min_version_ios`: lowest allowed version, e.g.
///   `1.0.3` or `1.0.3+5` (build number optional). Empty = no force update.
/// * `android_store_url` / `ios_store_url`: optional store links that
///   override the defaults below.
///
/// Fails open: any error, timeout or missing value lets the app continue, so
/// users are never locked out because of network or config problems.
class ForceUpdateService {
  const ForceUpdateService._();

  static const String _androidPackage = 'com.zerobugs.by3ly';

  static const String defaultAndroidStoreUrl =
      'https://play.google.com/store/apps/details?id=$_androidPackage';

  // TODO: put the real App Store id here (or set `ios_store_url` in
  // Remote Config), e.g. https://apps.apple.com/app/id1234567890
  static const String defaultIosStoreUrl = '';

  static Future<ForceUpdateResult> check({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return ForceUpdateResult.none;
    }
    try {
      return await _check().timeout(timeout);
    } catch (_) {
      return ForceUpdateResult.none;
    }
  }

  static Future<ForceUpdateResult> _check() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 4),
        // Short interval so a raised minimum reaches users quickly.
        minimumFetchInterval: kDebugMode
            ? Duration.zero
            : const Duration(minutes: 15),
      ),
    );
    await remoteConfig.setDefaults(const {
      'min_version_android': '',
      'min_version_ios': '',
      'android_store_url': '',
      'ios_store_url': '',
    });

    try {
      await remoteConfig.fetchAndActivate();
    } catch (_) {
      // Offline: fall back to the last activated (cached) values.
    }

    final isAndroid = Platform.isAndroid;
    final minVersion = remoteConfig
        .getString(isAndroid ? 'min_version_android' : 'min_version_ios')
        .trim();
    if (minVersion.isEmpty) return ForceUpdateResult.none;

    final info = await PackageInfo.fromPlatform();
    final current = '${info.version}+${info.buildNumber}';
    if (compareVersions(current, minVersion) >= 0) {
      return ForceUpdateResult.none;
    }

    final remoteUrl = remoteConfig
        .getString(isAndroid ? 'android_store_url' : 'ios_store_url')
        .trim();
    final storeUrl = remoteUrl.isNotEmpty
        ? remoteUrl
        : (isAndroid ? defaultAndroidStoreUrl : defaultIosStoreUrl);

    return ForceUpdateResult(
      isRequired: true,
      storeUrl: storeUrl.isEmpty ? null : storeUrl,
    );
  }

  /// Compares `x.y.z[+build]` strings. Returns <0, 0 or >0.
  /// The build number is only compared when [b] specifies one.
  @visibleForTesting
  static int compareVersions(String a, String b) {
    final aParts = a.split('+');
    final bParts = b.split('+');

    final aNums = _numbers(aParts.first);
    final bNums = _numbers(bParts.first);
    final length = aNums.length > bNums.length ? aNums.length : bNums.length;
    for (var i = 0; i < length; i++) {
      final x = i < aNums.length ? aNums[i] : 0;
      final y = i < bNums.length ? bNums[i] : 0;
      if (x != y) return x.compareTo(y);
    }

    if (bParts.length < 2) return 0;
    final aBuild = aParts.length > 1 ? int.tryParse(aParts[1]) ?? 0 : 0;
    final bBuild = int.tryParse(bParts[1]) ?? 0;
    return aBuild.compareTo(bBuild);
  }

  static List<int> _numbers(String version) => version
      .split('.')
      .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
      .toList();
}
