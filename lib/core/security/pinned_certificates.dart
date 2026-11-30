import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Public configuration for the TLS pinning introduced for finding F-04.
///
/// The two anchors below are CA certificates from the chain that currently
/// serves `by3li.axeviadigital.com` (verified live on 2026-11-30):
///
/// * [PinnedCertificateAnchors.primary] - Let's Encrypt `YE1` intermediate.
/// * [PinnedCertificateAnchors.backup] - ISRG `Root YE` (cross-signed).
///
/// Both were confirmed to work as trust anchors for the live endpoint. The
/// backup stays valid until 2032, so a leaf/intermediate renewal does not
/// require an app release. See `docs/certificate_pinning.md` before rotating.
class CertificatePins {
  static const host = 'by3li.axeviadigital.com';

  /// SHA-256 of the DER-encoded SubjectPublicKeyInfo of the current leaf.
  /// Used by the Android `network_security_config.xml` pin-set.
  static const leafSpkiSha256Base64 =
      '9MK6yh94LZq0WmmaYC7ECnje2vhhRbAF/UYfaVms88A=';

  /// SHA-256 of the DER-encoded SubjectPublicKeyInfo of the `YE1` intermediate.
  /// Backup pin for the Android `network_security_config.xml` pin-set.
  static const intermediateSpkiSha256Base64 =
      'brzvtCELCIZUo4sD/qPX0ccRtPsd3DY6RfmxpOU9oB4=';
}

/// A single trusted CA certificate that is allowed to anchor the API TLS chain.
class PinnedCertificateAnchor {
  const PinnedCertificateAnchor({
    required this.id,
    required this.derBase64,
    required this.notAfter,
    this.bootstrap = false,
  });

  /// Short, stable identifier used in logs and in the remote pin manifest.
  final String id;

  /// DER bytes of the certificate, base64 encoded.
  final String derBase64;

  /// Expiry of this certificate (UTC). An expired anchor is never trusted.
  final DateTime notAfter;

  /// Bundled anchors are the bootstrap trust that a remote manifest may add to,
  /// but never fully replace. This prevents a bad manifest from locking the app
  /// out of its own API.
  final bool bootstrap;

  List<int> get der => base64.decode(derBase64);

  bool isExpiredAt(DateTime now) => !now.isBefore(notAfter);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'derBase64': derBase64,
        'notAfter': notAfter.toUtc().toIso8601String(),
        'bootstrap': bootstrap,
      };

  factory PinnedCertificateAnchor.fromJson(Map<dynamic, dynamic> json) {
    final id = json['id'];
    final der = json['derBase64'];
    final notAfter = json['notAfter'];
    if (id is! String || id.isEmpty || id.length > 64) {
      throw const FormatException('pin anchor: invalid id');
    }
    if (der is! String) {
      throw const FormatException('pin anchor: invalid derBase64');
    }
    if (notAfter is! String) {
      throw const FormatException('pin anchor: invalid notAfter');
    }
    final decoded = base64.decode(der);
    if (decoded.length < 100 || decoded.length > 20000) {
      throw const FormatException('pin anchor: derBase64 has unexpected size');
    }
    final expiry = DateTime.tryParse(notAfter)?.toUtc();
    if (expiry == null) {
      throw const FormatException('pin anchor: unparsable notAfter');
    }
    return PinnedCertificateAnchor(
      id: id,
      derBase64: der,
      notAfter: expiry,
      bootstrap: json['bootstrap'] == true,
    );
  }
}

/// The CA anchors shipped with the app.
class PinnedCertificateAnchors {
  static final primary = PinnedCertificateAnchor(
    id: 'letsencrypt-ye1-intermediate-2025',
    derBase64:
        'MIICizCCAhGgAwIBAgIQXd1w3TH4AchcGGp6BLgK/jAKBggqhkjOPQQDAzAuMQswCQ'
        'YDVQQGEwJVUzENMAsGA1UEChMESVNSRzEQMA4GA1UEAxMHUm9vdCBZRTAeFw0yNTA5'
        'MDMwMDAwMDBaFw0yODA5MDIyMzU5NTlaMDMxCzAJBgNVBAYTAlVTMRYwFAYDVQQKEw1M'
        'ZXQncyBFbmNyeXB0MQwwCgYDVQQDEwNZRTEwdjAQBgcqhkjOPQIBBgUrgQQAIgNiAAQH'
        'ZVB1/mimla2hfSurylScjPMZaOJXLz/NnAc2sylm8WDyhU9Ccp+zASQi5vSwGGJjSGkl'
        'kD9fdPR8GpyDIOIjCEfrnbt/v+ZSEPLLEGbaM6EccDbN7p9xteIm2Avf+ryjge4wgesw'
        'DgYDVR0PAQH/BAQDAgGGMBMGA1UdJQQMMAoGCCsGAQUFBwMBMBIGA1UdEwEB/wQIMAYB'
        'Af8CAQAwHQYDVR0OBBYEFLsgykcL/tflnPmPCSqjjDdFsbzYMB8GA1UdIwQYMBaAFKPI'
        'JlqOoUzQNWP8myPIOq5W809WMDIGCCsGAQUFBwEBBCYwJDAiBggrBgEFBQcwAoYWaHR0'
        'cDovL3llLmkubGVuY3Iub3JnLzATBgNVHSAEDDAKMAgGBmeBDAECATAnBgNVHR8EIDAe'
        'MBygGqAYhhZodHRwOi8veWUuYy5sZW5jci5vcmcvMAoGCCqGSM49BAMDA2gAMGUCMQDg'
        'jUEahFT/h3DRakqiPZpLvPgfZwkt6K2EOMmh1nvEzl83eMLYcod4GCl3b0J1Nn0CMBNY'
        'mEQJb4CEG5WoOe7aRn/LVKu6saHmHEynI7ysIPd8zQsK1HdmhlHKlw9Z5GpGvA==',
    notAfter: DateTime.utc(2028, 9, 2, 23, 59, 59),
    bootstrap: true,
  );

  static final backup = PinnedCertificateAnchor(
    id: 'isrg-root-ye-2026',
    derBase64:
        'MIICpjCCAiugAwIBAgIRAIchZfw0tuX7qK3Vs3BftTowCgYIKoZIzj0EAwMwTzELMAkG'
        'A1UEBhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2VhcmNoIEdyb3Vw'
        'MRUwEwYDVQQDEwxJU1JHIFJvb3QgWDIwHhcNMjYwNTEzMDAwMDAwWhcNMzIwOTAyMjM1'
        'OTU5WjAuMQswCQYDVQQGEwJVUzENMAsGA1UEChMESVNSRzEQMA4GA1UEAxMHUm9vdCBZ'
        'RTB2MBAGByqGSM49AgEGBSuBBAAiA2IABDwS/6vhrcVqcbBo+wgdI3fwn9x7DNJJOY/lT'
        'Oti0vkwuRN87RhEhTH17E7XyFjWsPYhIPt/wzOqxTd2b+4ZJNy9ID04YywF9U5zasDVyG'
        'SNErVNtz8uSGh5izW87j77GaOB6zCB6DAOBgNVHQ8BAf8EBAMCAQYwEwYDVR0lBAwwCgY'
        'IKwYBBQUHAwEwDwYDVR0TAQH/BAUwAwEB/zAdBgNVHQ4EFgQUo8gmWo6hTNA1Y/ybI8g6'
        'rlbzT1YwHwYDVR0jBBgwFoAUfEKWrt5LSDv6kviejM9ti6lyN5UwMgYIKwYBBQUHAQEE'
        'JjAkMCIGCCsGAQUFBzAChhZodHRwOi8veDIuaS5sZW5jci5vcmcvMBMGA1UdIAQMMAow'
        'CAYGZ4EMAQIBMCcGA1UdHwQgMB4wHKAaoBiGFmh0dHA6Ly94Mi5jLmxlbmNyLm9yZy8w'
        'CgYIKoZIzj0EAwMDaQAwZgIxAMU19WCtmxVND8UHBZRoma49Z7jPs64Dma0eTu1OChVb'
        'B/2J7GV3nvYKAx54uk1G9QIxAO0miLVJu8PLNiXXXkiE/gsK3CTRTF/aeo4bMX42Zw40c'
        'sRU6AC26hSW1/IWaas6dg==',
    notAfter: DateTime.utc(2032, 9, 2, 23, 59, 59),
    bootstrap: true,
  );

  static final List<PinnedCertificateAnchor> bundled = [primary, backup];
  static final Set<String> bootstrapIds = {primary.id, backup.id};
}

/// A remotely delivered pin manifest.
///
/// The backend contract is documented in `docs/certificate_pinning.md`. The
/// manifest is fetched over the already-pinned connection, so a rogue user CA
/// cannot forge it. It is cached locally and applied on the next launch.
class PinManifest {
  const PinManifest({
    required this.version,
    required this.host,
    required this.anchors,
    this.notAfter,
  });

  final int version;
  final String host;
  final List<PinnedCertificateAnchor> anchors;
  final DateTime? notAfter;

  bool isExpiredAt(DateTime now) =>
      notAfter != null && !now.isBefore(notAfter!);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': version,
        'host': host,
        if (notAfter != null) 'notAfter': notAfter!.toUtc().toIso8601String(),
        'anchors': anchors.map((a) => a.toJson()).toList(),
      };

  factory PinManifest.parse(String raw) {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('pin manifest: root must be an object');
    }
    final version = decoded['version'];
    final host = decoded['host'];
    final anchorsRaw = decoded['anchors'];
    if (version is! int || version < 1) {
      throw const FormatException('pin manifest: invalid version');
    }
    if (host != CertificatePins.host) {
      throw const FormatException('pin manifest: unexpected host');
    }
    if (anchorsRaw is! List || anchorsRaw.isEmpty || anchorsRaw.length > 8) {
      throw const FormatException('pin manifest: invalid anchors');
    }
    final anchors = <PinnedCertificateAnchor>[
      for (final item in anchorsRaw)
        if (item is Map) PinnedCertificateAnchor.fromJson(item),
    ];
    if (anchors.length != anchorsRaw.length) {
      throw const FormatException('pin manifest: invalid anchor entry');
    }
    DateTime? notAfter;
    final expiry = decoded['notAfter'];
    if (expiry is String) {
      notAfter = DateTime.tryParse(expiry)?.toUtc();
      if (notAfter == null) {
        throw const FormatException('pin manifest: unparsable notAfter');
      }
    }
    return PinManifest(
      version: version,
      host: host as String,
      anchors: anchors,
      notAfter: notAfter,
    );
  }
}

/// Accepts a manifest only if it is newer, unexpired, well-scoped and keeps at
/// least one bundled bootstrap anchor (so an update can never lock the app out).
bool canApplyPinManifest(
  PinManifest manifest, {
  required int currentVersion,
  DateTime? now,
}) {
  final at = now ?? DateTime.now().toUtc();
  if (manifest.host != CertificatePins.host) return false;
  if (manifest.version <= currentVersion) return false;
  if (manifest.isExpiredAt(at)) return false;
  if (manifest.anchors.any((a) => a.isExpiredAt(at))) return false;
  return manifest.anchors.any((a) => a.bootstrap);
}

/// Bundled anchors plus any valid anchors from a cached manifest.
///
/// Expired anchors are dropped. Bundled anchors are always kept (subject to
/// expiry) so that a manifest can add rotation anchors but never remove the
/// local bootstrap trust.
List<PinnedCertificateAnchor> effectivePinAnchors(
  PinManifest? manifest, {
  DateTime? now,
}) {
  final at = now ?? DateTime.now().toUtc();
  final result = <PinnedCertificateAnchor>[];
  final seen = <String>{};
  for (final anchor in [
    ...PinnedCertificateAnchors.bundled,
    if (manifest != null) ...manifest.anchors,
  ]) {
    if (anchor.isExpiredAt(at)) continue;
    if (seen.add(anchor.derBase64)) result.add(anchor);
  }
  return result;
}

/// SHA-256 of the complete DER-encoded SubjectPublicKeyInfo.
///
/// This is the value Android's `<pin digest="SHA-256">` expects. It is also
/// used by the unit tests to verify the published pin values.
String spkiSha256Base64(List<int> certificateDer) {
  final spki = _extractSpkiDer(certificateDer);
  return base64.encode(sha256.convert(spki).bytes);
}

class _Tlv {
  const _Tlv(this.tag, this.raw, this.content, this.end);

  final int tag;
  final List<int> raw;
  final List<int> content;
  final int end;
}

_Tlv _readTlv(List<int> bytes, int start) {
  if (start + 2 > bytes.length) {
    throw const FormatException('certificate DER: truncated TLV');
  }
  final tag = bytes[start];
  var cursor = start + 1;
  var length = bytes[cursor++];
  if (length & 0x80 != 0) {
    final count = length & 0x7f;
    if (count == 0 || count > 4 || cursor + count > bytes.length) {
      throw const FormatException('certificate DER: invalid length');
    }
    length = 0;
    for (var i = 0; i < count; i++) {
      length = (length << 8) | bytes[cursor++];
    }
  }
  if (cursor + length > bytes.length) {
    throw const FormatException('certificate DER: value exceeds input');
  }
  return _Tlv(
    tag,
    bytes.sublist(start, cursor + length),
    bytes.sublist(cursor, cursor + length),
    cursor + length,
  );
}

/// Minimal DER walk: Certificate -> TBSCertificate -> SubjectPublicKeyInfo.
List<int> _extractSpkiDer(List<int> certificateDer) {
  final certificate = _readTlv(certificateDer, 0);
  if (certificate.tag != 0x30) {
    throw const FormatException('certificate DER: expected SEQUENCE');
  }
  final tbs = _readTlv(certificate.content, 0);
  if (tbs.tag != 0x30) {
    throw const FormatException('certificate DER: expected TBSCertificate');
  }
  final fields = <_Tlv>[];
  var cursor = 0;
  while (cursor < tbs.content.length) {
    final field = _readTlv(tbs.content, cursor);
    fields.add(field);
    cursor = field.end;
  }
  final offset = fields.isNotEmpty && fields.first.tag == 0xa0 ? 1 : 0;
  // [version] serialNumber signature issuer validity subject SPKI
  const spkiIndex = 5;
  if (fields.length <= offset + spkiIndex) {
    throw const FormatException('certificate DER: SPKI not found');
  }
  final spki = fields[offset + spkiIndex];
  if (spki.tag != 0x30) {
    throw const FormatException('certificate DER: invalid SPKI');
  }
  return spki.raw;
}
