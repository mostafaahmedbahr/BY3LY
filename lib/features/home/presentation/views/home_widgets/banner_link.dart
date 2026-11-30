import 'package:by3ly/core/utils/external_link_guard.dart';

/// Pure helpers for banner deep links — extracted for unit testing.
class BannerLink {
  const BannerLink._();

  /// Normalizes a server-provided link into an allowlisted launchable URI.
  ///
  /// Returns null for blank input, non-HTTPS schemes, unknown hosts and user
  /// info tricks, so callers silently skip unsafe/broken banners (F-10).
  static String? normalizeUrl(String? raw) =>
      ExternalLinkGuard.allow(raw)?.toString();
}
