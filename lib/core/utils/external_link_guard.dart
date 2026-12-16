/// Allowlist for every user-tappable external web link.
///
/// Banner links and links inside server-provided HTML are attacker-influenced
/// content: without a guard they can send users to phishing/malware sites.
/// Only `https://` URLs whose host is explicitly listed here may be launched.
/// `mailto:`/`tel:` actions are built locally from app-owned constants and
/// never pass through this guard.
library;

import 'package:by3ly/core/app_services/remote_services/end_points.dart';

class ExternalLinkGuard {
  const ExternalLinkGuard._();

  static const String allowedScheme = 'https';

  /// Exact hosts only: no wildcards, no subdomains, no user-info tricks.
  /// The API host is derived from [EndPoints.baseUrl] so it cannot drift.
  static final Set<String> allowedHosts = {
    Uri.parse(EndPoints.baseUrl).host.toLowerCase(),
    'by3li.com', // official brand site (matches the support email domain)
  };

  static final RegExp _schemePrefix = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]*:');
  static final RegExp _whitespace = RegExp(r'\s');

  /// Returns the launchable URI when [raw] is an allowed HTTPS link,
  /// otherwise `null`. Callers must silently ignore `null`.
  static Uri? allow(String? raw) {
    if (raw == null) return null;
    final value = raw.trim();
    if (value.isEmpty || _whitespace.hasMatch(value)) return null;

    var candidate = value;
    if (!_schemePrefix.hasMatch(candidate)) {
      // Bare host or protocol-relative URL: normalize before parsing so
      // `//evil.com` is still checked against the allowlist.
      candidate = candidate.startsWith('//')
          ? '$allowedScheme:$candidate'
          : '$allowedScheme://$candidate';
    }

    final uri = Uri.tryParse(candidate);
    if (uri == null) return null;
    if (uri.scheme.toLowerCase() != allowedScheme) return null;
    if (uri.userInfo.isNotEmpty) return null;
    if (uri.hasPort && uri.port != 443) return null;

    final host = uri.host.toLowerCase();
    if (host.isEmpty || !allowedHosts.contains(host)) return null;

    return uri;
  }
}
