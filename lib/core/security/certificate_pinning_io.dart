import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import 'pinned_certificates.dart';

/// `SecurityContext.setTrustedCertificatesBytes` expects PEM contents, not raw
/// DER, so wrap the stored DER base64 in a standard PEM envelope.
List<int> _anchorPemBytes(PinnedCertificateAnchor anchor) {
  final der = anchor.derBase64;
  final buffer = StringBuffer('-----BEGIN CERTIFICATE-----\n');
  for (var i = 0; i < der.length; i += 64) {
    buffer.writeln(der.substring(i, math.min(i + 64, der.length)));
  }
  buffer.write('-----END CERTIFICATE-----\n');
  return utf8.encode(buffer.toString());
}

/// Builds an [HttpClient] whose trust store contains ONLY the supplied anchors.
///
/// Using `SecurityContext(withTrustedRoots: false)` means user-installed CAs,
/// corporate inspection roots and malware-added roots are never consulted.
/// Normal chain, hostname and validity checks still run inside BoringSSL - this
/// adds pinning, it does not weaken TLS verification.
HttpClient buildPinnedHttpClient(List<PinnedCertificateAnchor> anchors) {
  final now = DateTime.now().toUtc();
  final context = SecurityContext(withTrustedRoots: false);
  var trusted = 0;
  for (final anchor in anchors) {
    if (anchor.isExpiredAt(now)) continue;
    try {
      context.setTrustedCertificatesBytes(_anchorPemBytes(anchor));
      trusted++;
    } on Object {
      // A malformed/expired anchor must never disable pinning; skip it and
      // fail closed below if no usable anchor remains.
      continue;
    }
  }
  if (trusted == 0) {
    throw StateError(
      'No usable certificate pinning anchor; refusing to create an HttpClient.',
    );
  }
  return HttpClient(context: context)
    ..idleTimeout = const Duration(seconds: 5);
}

/// Installs the pinned client factory on a Dio instance.
///
/// The provider is read when Dio creates its underlying `HttpClient`, so an
/// updated manifest picked up before that point is honoured. Use
/// [reconfigureCertificatePinning] to apply a manifest to an existing Dio.
void configureCertificatePinning(
  Dio dio,
  List<PinnedCertificateAnchor> Function() anchorsProvider,
) {
  final adapter = dio.httpClientAdapter;
  if (adapter is IOHttpClientAdapter) {
    adapter.createHttpClient = () => buildPinnedHttpClient(anchorsProvider());
  }
}

/// Replaces Dio's adapter so a newly fetched manifest takes effect immediately.
void reconfigureCertificatePinning(
  Dio dio,
  List<PinnedCertificateAnchor> anchors,
) {
  final adapter = IOHttpClientAdapter()
    ..createHttpClient = () => buildPinnedHttpClient(anchors);
  dio.httpClientAdapter = adapter;
}
