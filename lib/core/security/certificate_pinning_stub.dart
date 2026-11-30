import 'package:dio/dio.dart';

import 'pinned_certificates.dart';

/// Web/desktop-browser stub: Flutter's browser HTTP stack is protected by the
/// browser's own TLS validation and cannot accept a dart:io SecurityContext.
void configureCertificatePinning(
  Dio dio,
  List<PinnedCertificateAnchor> Function() anchorsProvider,
) {}

void reconfigureCertificatePinning(
  Dio dio,
  List<PinnedCertificateAnchor> anchors,
) {}
