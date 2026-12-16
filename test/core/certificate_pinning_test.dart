import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:by3ly/core/security/certificate_pinning_io.dart';
import 'package:by3ly/core/security/pin_rotation_manager.dart';
import 'package:by3ly/core/security/pinned_certificates.dart';

// Live leaf certificate captured from by3li.axeviadigital.com on 2026-11-30.
// Used to prove the published Android pin-set values match the real chain.
const leafDerBase64 =
    'MIIDpDCCAyugAwIBAgISBVJ1uxOkGvNnTH6nJsoog6xQMAoGCCqGSM49BAMDMDMxCzAJBgNV'
    'BAYTAlVTMRYwFAYDVQQKEw1MZXQncyBFbmNyeXB0MQwwCgYDVQQDEwNZRTEwHhcNMjYxMTIx'
    'MjA1NDI3WhcNMjcwMjE5MjA1NDI2WjAiMSAwHgYDVQQDExdieTNsaS5heGV2aWFkaWdpdGFs'
    'LmNvbTBZMBMGByqGSM49AgEGCCqGSM49AwEHA0IABGtnxQAaxnNgrGo+34iVNLbboiRcq7Cn5'
    'PpPrrY72R3YuuCGlbWOAPiou4CISeHTz1AJM63gbyS3fJpFs56e1kWjggIuMIICKjAOBgNVHQ8B'
    'Af8EBAMCB4AwEwYDVR0lBAwwCgYIKwYBBQUHAwEwDAYDVR0TAQH/BAIwADAdBgNVHQ4EFgQU+k'
    'nZ+o7lBLmEnia3UVMUx01V1O8wHwYDVR0jBBgwFoAUuyDKRwv+1+Wc+Y8JKqOMN0WxvNgwMwYIK'
    'wYBBQUHAQEEJzAlMCMGCCsGAQUFBzAChhdodHRwOi8veWUxLmkubGVuY3Iub3JnLzAiBgNVHREE'
    'GzAZghdieTNsaS5heGV2aWFkaWdpdGFsLmNvbTATBgNVHSAEDDAKMAgGBmeBDAECATAuBgNVHR8E'
    'JzAlMCOgIaAfhh1odHRwOi8veWUxLmMubGVuY3Iub3JnLzgxLmNybDCCARUGCisGAQQB1nkCBAIE'
    'ggEFBIIBAQD/AH4AjspHC6zeavOiBrCkeoS3Rv4fxr+VPiXmm07kAkjzxugAAAGiABkmRAAIAAAFA'
    'FG7kp8EAwBHMEUCIQDHnYO+8SwNA05/3lxeWhIf43+WpObagK9tJKk/HMdWkgIgP6aZWYerxyJr10'
    'ljvKcClcDCQOQbG6sWJsxz0CRLs+4AfQBZbmwzhpSyWXKiVsig6N2QSnboCD3ahzsBCDgoFDzuWQA'
    'AAaIAGSxrAAgAAAUALKXyqwQDAEYwRAIgVZ03WTYNqTtEJHT2s+PrNFU5LmRnvTzFKHYbMMkzb8o'
    'CIHaQF8OKW8OzOoSbjnxksneMjXZjdTwqlzdr0BkZ1puQMAoGCCqGSM49BAMDA2cAMGQCMCGtXEb4'
    'FZiRtBjkcPSnL0igiE+4K1WJFzi4Nw1Iu41iWop7YcAuhAQ8Q9ek2wcxnwIwWEpcQsgRRI+YziSmns'
    '4rwEiSPRIFZllJSvwgQrfhgPMiiYRSq7jH2GGGdYtSxOpb';

PinManifest manifestWith({
  required int version,
  required List<PinnedCertificateAnchor> anchors,
  DateTime? notAfter,
}) {
  return PinManifest(
    version: version,
    host: CertificatePins.host,
    anchors: anchors,
    notAfter: notAfter,
  );
}

void main() {
  group('SPKI pins', () {
    test('leaf and intermediate hashes match the live chain', () {
      expect(
        spkiSha256Base64(base64.decode(leafDerBase64)),
        CertificatePins.leafSpkiSha256Base64,
      );
      expect(
        spkiSha256Base64(PinnedCertificateAnchors.primary.der),
        CertificatePins.intermediateSpkiSha256Base64,
      );
      // ISRG Root YE - published SPKI hash of the cross-signed root.
      expect(
        spkiSha256Base64(PinnedCertificateAnchors.backup.der),
        'sCkq5UWXjg+7mKu9lMhhYF5bGLsy7VI/UNW3tccdR7w=',
      );
    });

    test('rejects malformed DER', () {
      expect(
        () => spkiSha256Base64(const [0x30, 0x00]),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => spkiSha256Base64(const [0x01, 0x01, 0x00]),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('pin manifest validation', () {
    final now = DateTime.utc(2026, 11, 30);
    final newAnchor = PinnedCertificateAnchor(
      id: 'next-ye1-intermediate',
      derBase64: PinnedCertificateAnchors.primary.derBase64,
      notAfter: DateTime.utc(2030, 1, 1),
    );

    test('parses a valid manifest', () {
      final json = manifestWith(
        version: 2,
        anchors: [newAnchor, PinnedCertificateAnchors.primary],
      ).toJson();
      final parsed = PinManifest.parse(jsonEncode(json));
      expect(parsed.version, 2);
      expect(parsed.anchors, hasLength(2));
      expect(canApplyPinManifest(parsed, currentVersion: 1, now: now), isTrue);
    });

    test('rejects rollback, wrong host, expiry and missing bootstrap', () {
      final valid = manifestWith(
        version: 2,
        anchors: [newAnchor, PinnedCertificateAnchors.primary],
      );
      expect(
        canApplyPinManifest(valid, currentVersion: 2, now: now),
        isFalse,
        reason: 'same/older version must be rejected',
      );
      expect(
        canApplyPinManifest(
          PinManifest(
            version: 3,
            host: 'evil.example.com',
            anchors: valid.anchors,
          ),
          currentVersion: 1,
          now: now,
        ),
        isFalse,
      );
      expect(
        canApplyPinManifest(
          manifestWith(
            version: 3,
            anchors: valid.anchors,
            notAfter: DateTime.utc(2026, 1, 1),
          ),
          currentVersion: 1,
          now: now,
        ),
        isFalse,
      );
      expect(
        canApplyPinManifest(
          manifestWith(version: 3, anchors: [newAnchor]),
          currentVersion: 1,
          now: now,
        ),
        isFalse,
        reason: 'manifest without a bundled bootstrap pin must be rejected',
      );
    });

    test('rejects malformed payloads', () {
      expect(
        () => PinManifest.parse('not json'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => PinManifest.parse(jsonEncode({'version': 1})),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => PinManifest.parse(
          jsonEncode({
            'version': 1,
            'host': CertificatePins.host,
            'anchors': [
              {
                'id': 'x',
                'derBase64': '!!!',
                'notAfter': '2030-01-01T00:00:00Z',
              },
            ],
          }),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('expired anchors are removed and bootstrap stays available', () {
      final effective = effectivePinAnchors(
        manifestWith(
          version: 2,
          anchors: [
            PinnedCertificateAnchor(
              id: 'expired',
              derBase64: PinnedCertificateAnchors.primary.derBase64,
              notAfter: DateTime.utc(2020, 1, 1),
            ),
            PinnedCertificateAnchors.backup,
          ],
        ),
        now: now,
      );
      expect(effective, isNotEmpty);
      expect(
        effective.map((a) => a.id),
        contains(PinnedCertificateAnchors.backup.id),
      );
      expect(effective.map((a) => a.id), isNot(contains('expired')));
      expect(
        effectivePinAnchors(null, now: now).map((a) => a.id),
        contains(PinnedCertificateAnchors.primary.id),
      );
    });
  });

  group('rotation manager', () {
    test('loads cached manifest and exposes rotated anchors', () async {
      final store = InMemoryPinStore();
      final manifest = manifestWith(
        version: 4,
        anchors: [
          PinnedCertificateAnchors.primary,
          PinnedCertificateAnchors.backup,
        ],
      );
      await store.write(jsonEncode(manifest.toJson()));

      final manager = PinRotationManager(store: store);
      await manager.load();

      expect(manager.activeManifest?.version, 4);
      expect(
        manager.anchors.map((a) => a.id),
        contains(PinnedCertificateAnchors.primary.id),
      );
    });

    test('ignores corrupt cache', () async {
      final store = InMemoryPinStore();
      await store.write('{broken');
      final manager = PinRotationManager(store: store);
      await manager.load();
      expect(manager.activeManifest, isNull);
      expect(manager.anchors, equals(PinnedCertificateAnchors.bundled));
    });
  });

  group('Dio adapter', () {
    test(
      'installs a pinned HttpClient factory and fails closed with no anchors',
      () {
        final dio = Dio();
        configureCertificatePinning(
          dio,
          () => PinnedCertificateAnchors.bundled,
        );
        final adapter = dio.httpClientAdapter;
        expect(adapter, isA<IOHttpClientAdapter>());
        expect((adapter as IOHttpClientAdapter).createHttpClient, isNotNull);

        final client = adapter.createHttpClient!();
        expect(client, isA<HttpClient>());
        client.close();

        final failing = IOHttpClientAdapter()
          ..createHttpClient = () => buildPinnedHttpClient(const []);
        expect(() => failing.createHttpClient!(), throwsA(isA<StateError>()));
      },
    );
  });
}
