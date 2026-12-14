import 'dart:convert';

import 'package:dio/dio.dart';

import '../app_services/local_services/cache_helper.dart';
import '../app_services/remote_services/end_points.dart';
import '../extensions/log.dart';
import 'pinned_certificates.dart';

/// Persistence for the remote pin manifest. Kept as an interface so rotation
/// can be unit-tested without SharedPreferences.
abstract class PinStore {
  Future<String?> read();
  Future<void> write(String value);
}

class InMemoryPinStore implements PinStore {
  String? _value;

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String value) async => _value = value;
}

/// Stores the manifest in the same SharedPreferences instance as the rest of
/// the app cache. `CacheHelper.init()` must have run before [read].
class CacheHelperPinStore implements PinStore {
  const CacheHelperPinStore({this.key = PinRotationManager.cacheKey});

  final String key;

  @override
  Future<String?> read() async {
    final value = CacheHelper.getData(key: key);
    return value is String ? value : null;
  }

  @override
  Future<void> write(String value) async {
    await CacheHelper.saveData(key: key, value: value);
  }
}

/// Loads, validates and caches remotely rotated certificate anchors.
///
/// The manifest is fetched from the API host over the already-pinned TLS
/// connection. It can only ADD anchors to the bundled bootstrap set, must be a
/// strictly newer version and must not be expired. Failure is always safe: the
/// previously cached/bundled anchors stay in force.
class PinRotationManager {
  PinRotationManager({PinStore? store}) : _store = store ?? InMemoryPinStore();

  static const cacheKey = 'certificatePinManifest';

  final PinStore _store;
  PinManifest? _manifest;
  int _version = 0;

  /// Notified after a manifest is accepted, so the Dio adapter can be rebuilt.
  void Function(List<PinnedCertificateAnchor>)? onAnchorsChanged;

  List<PinnedCertificateAnchor> get anchors => effectivePinAnchors(_manifest);

  PinManifest? get activeManifest => _manifest;

  /// Restores a previously validated manifest from local storage.
  Future<void> load() async {
    final raw = await _store.read();
    if (raw == null) return;
    try {
      final manifest = PinManifest.parse(raw);
      // Version 0 means "no cached version": accept any well-formed manifest.
      if (!canApplyPinManifest(
        manifest,
        currentVersion: 0,
        now: DateTime.now().toUtc(),
      )) {
        return;
      }
      _manifest = manifest;
      _version = manifest.version;
    } on Object catch (e) {
      // Corrupt or outdated cache is ignored; bundled pins still apply.
      logWarning('PinRotationManager: ignoring cached manifest — $e');
    }
  }

  /// Fetches and (if valid) activates a new manifest.
  ///
  /// Returns true only when a new manifest was accepted and persisted.
  Future<bool> refresh(Dio dio) async {
    try {
      final response = await dio.get<String>(
        EndPoints.certificatePins,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
        ),
      );
      final body = response.data;
      if (body == null) return false;
      final manifest = PinManifest.parse(body);
      if (!canApplyPinManifest(
        manifest,
        currentVersion: _version,
        now: DateTime.now().toUtc(),
      )) {
        return false;
      }
      _manifest = manifest;
      _version = manifest.version;
      await _store.write(jsonEncode(manifest.toJson()));
      onAnchorsChanged?.call(anchors);
      return true;
    } on Object catch (e) {
      // Offline, 404 (backend contract not deployed yet), malformed payload or
      // rejected manifest: keep the current, known-good anchors.
      logWarning('PinRotationManager: refresh skipped — $e');
      return false;
    }
  }
}
