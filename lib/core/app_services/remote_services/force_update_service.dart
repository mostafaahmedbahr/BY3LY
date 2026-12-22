import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../extensions/log.dart';
import 'app_version_service.dart';

/// Result of the startup version check.
class ForceUpdateResult {
  const ForceUpdateResult({
    required this.isRequired,
    this.storeUrl,
    this.message,
    this.currentVersion,
    this.requiredVersion,
  });

  /// No update needed (or the check could not run): continue normally.
  static const none = ForceUpdateResult(isRequired: false);

  final bool isRequired;
  final String? storeUrl;

  /// Optional text from the backend (`update_message`); empty = default text.
  final String? message;

  /// Installed `x.y.z` and the version the backend asks for.
  final String? currentVersion;
  final String? requiredVersion;
}

/// Version-driven switches read across the app.
class AppVersionGate {
  const AppVersionGate._();

  /// False when the backend `android` / `ios` version is not equal to the
  /// installed version: every payment entry point (packages, wallet, balance,
  /// paid ads) is hidden and the rest of the app works normally.
  /// Set by [ForceUpdateService.check] during splash; true until then and
  /// when the check fails.
  static bool paymentsAllowed = true;
}

/// Startup check against the backend `app-version` endpoint.
///
/// * Force update: if the installed version (`x.y.z`, build number ignored)
///   is lower than `data.version`, the update screen is shown and sends the
///   user to Google Play or the App Store. Equal or higher opens normally.
/// * Payments: sets [AppVersionGate.paymentsAllowed] from `data.android` /
///   `data.ios` for the current platform.
///
/// Fails open: any error, timeout or missing value lets the app continue, so
/// users are never locked out because of network or backend problems.
class ForceUpdateService {
  const ForceUpdateService._();

  static const String _appId = 'com.zerobugs.by3ly';

  static const String androidStoreUrl =
      'https://play.google.com/store/apps/details?id=$_appId';

  /// Set this once the app is live, e.g. https://apps.apple.com/app/id1234567890
  /// While empty, the link is looked up from the bundle id at runtime.
  static const String iosStoreUrl = '';

  static Future<ForceUpdateResult> check({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return ForceUpdateResult.none;
    }
    try {
      return await _check().timeout(timeout);
    } catch (e) {
      logError('[ForceUpdate] check skipped: $e');
      return ForceUpdateResult.none;
    }
  }

  static Future<ForceUpdateResult> _check() async {
    final model = await AppVersionService.fetch();
    if (model == null || !model.status) return ForceUpdateResult.none;

    final isAndroid = Platform.isAndroid;
    final info = await PackageInfo.fromPlatform();
    final current = info.version; // x.y.z without the build number

    // Payments: shown only when the platform version equals the installed one.
    final platformVersion = (isAndroid ? model.data.android : model.data.ios)
        .trim();
    AppVersionGate.paymentsAllowed =
        platformVersion.isEmpty ||
        compareVersions(current, platformVersion) == 0;
    logSuccess(
      '[Payments] installed: $current | '
      '${isAndroid ? 'android' : 'ios'}: $platformVersion | '
      'enabled: ${AppVersionGate.paymentsAllowed}',
    );

    // Force update: driven by `data.version` only.
    final required = model.data.version.trim();
    if (required.isEmpty) return ForceUpdateResult.none;

    final needsUpdate = isOutdated(current, required);
    logSuccess(
      '[ForceUpdate] installed: $current | required: $required | '
      'update: $needsUpdate',
    );
    if (!needsUpdate) return ForceUpdateResult.none;

    final storeUrl = isAndroid ? androidStoreUrl : await _iosStoreUrl();
    final message = model.data.updateMessage.trim();
    return ForceUpdateResult(
      isRequired: true,
      storeUrl: storeUrl,
      message: message.isEmpty ? null : message,
      currentVersion: current,
      requiredVersion: required,
    );
  }

  static Future<String?> _iosStoreUrl() async {
    if (iosStoreUrl.isNotEmpty) return iosStoreUrl;
    try {
      final res = await Dio().get<dynamic>(
        'https://itunes.apple.com/lookup',
        queryParameters: {'bundleId': _appId},
      );
      final data = res.data is String
          ? null
          : Map<String, dynamic>.from(res.data as Map);
      final results = data?['results'] as List?;
      if (results != null && results.isNotEmpty) {
        final url = (results.first as Map)['trackViewUrl'] as String?;
        if (url != null && url.isNotEmpty) return url;
      }
    } catch (e) {
      logWarning('[ForceUpdate] App Store lookup failed: $e');
    }
    return null;
  }

  /// True only when [current] is lower than [required]; an equal or higher
  /// installed version never needs an update.
  @visibleForTesting
  static bool isOutdated(String current, String required) =>
      compareVersions(current, required) < 0;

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
