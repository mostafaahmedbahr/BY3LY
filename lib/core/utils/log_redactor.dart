/// Helpers that strip credentials and PII before anything reaches a log.
///
/// Logging helpers (`lib/core/extensions/log.dart`) are `kDebugMode`-gated,
/// but debug/profile builds are often shared with testers. Never put a raw
/// token, password, OTP, device token or signed URL into a log statement —
/// always pass it through one of the functions below first.
library;

/// Replacement marker used for every value that must not be logged.
const String kRedacted = '[REDACTED]';

/// Key fragments (case/punctuation insensitive) whose values are secrets.
const List<String> _sensitiveKeyFragments = [
  'token',
  'password',
  'passwd',
  'passcode',
  'passphrase',
  'secret',
  'otp',
  'activationcode',
  'credential',
  'apikey',
  'cookie',
  'authorization',
  'email',
  'phone',
  'mobile',
  'session',
  'pin',
];

final RegExp _bearerPattern = RegExp(
  r'bearer\s+[A-Za-z0-9._~+/-]+=*',
  caseSensitive: false,
);
final RegExp _jwtPattern = RegExp(
  r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
);
final RegExp _pairPattern = RegExp(
  r'''(['"]?[A-Za-z_][\w.\-\[\]]*['"]?)\s*([:=])\s*("[^"]*"|'[^']*'|[^\s,;}\)\]]+)''',
);
final RegExp _queryPattern = RegExp(r'([?&][A-Za-z0-9_\-.]+=)[^&\s#]+');

/// True when [key] names a value that must never appear in a log.
bool isSensitiveKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (normalized == 'code') return true;
  return _sensitiveKeyFragments.any(normalized.contains);
}

/// Keeps only enough of a secret to correlate logs, never the whole value.
String maskSecret(String? value) {
  if (value == null || value.isEmpty) return '<none>';
  if (value.length <= 8) return kRedacted;
  return '${value.substring(0, 4)}\u2026${value.substring(value.length - 4)}';
}

/// Scrubs secrets embedded in free-form strings (errors, `toString()` output,
/// URLs with signed query strings, `key=value` traces, JWTs).
String redactString(String? text) {
  if (text == null || text.isEmpty) return '';

  var result = text.replaceAllMapped(
    _bearerPattern,
    (match) => 'Bearer $kRedacted',
  );
  result = result.replaceAllMapped(_jwtPattern, (_) => kRedacted);
  result = result.replaceAllMapped(_pairPattern, (match) {
    final rawKey = match.group(1)!;
    final key = rawKey.replaceAll('"', '').replaceAll("'", '');
    if (!isSensitiveKey(key)) return match.group(0)!;
    return '$rawKey${match.group(2)}$kRedacted';
  });
  // Signed asset URLs hide credentials in query parameters under names we
  // cannot enumerate, so drop every query value.
  result = result.replaceAllMapped(
    _queryPattern,
    (match) => '${match.group(1)}$kRedacted',
  );
  return result;
}

/// Deeply redacts maps/lists (including Dio headers, bodies and query maps).
Object? redactValue(Object? value) {
  if (value == null || value is num || value is bool) return value;
  if (value is Map) return redactMap(value);
  if (value is Iterable) return value.map(redactValue).toList(growable: false);
  // Custom types (e.g. Dio FormData) may print their fields via toString().
  return redactString(value.toString());
}

/// Redacts a map without mutating the original.
Map<String, dynamic> redactMap(Map? input) {
  final result = <String, dynamic>{};
  if (input == null) return result;
  input.forEach((key, value) {
    final name = key.toString();
    result[name] = isSensitiveKey(name) ? kRedacted : redactValue(value);
  });
  return result;
}

/// Log-safe string for any object.
String redact(Object? value) {
  if (value == null) return 'null';
  if (value is String) return redactString(value);
  if (value is num || value is bool) return value.toString();
  return redactValue(value).toString();
}

/// Scheme + host + path only: no query string, fragment or user info.
String safeUrl(String? raw) {
  if (raw == null || raw.isEmpty) return '<empty>';
  final uri = Uri.tryParse(raw);
  if (uri == null) return kRedacted;
  final scheme = uri.hasScheme ? '${uri.scheme}://' : '';
  final host = uri.host.isNotEmpty ? uri.host : '';
  return '$scheme$host${uri.path}';
}

/// Log-safe endpoint for a request URI (drops tokens in the query string).
String safeEndpoint(Uri uri) => safeUrl(uri.toString());
