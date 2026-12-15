// Home endpoint payloads are not perfectly typed on the server: ints arrive as
// strings, booleans as 0/1, image lists mix URLs with objects, and a single
// junk entry must never take the whole home screen down. Every home parser
// goes through these readers for that reason.

/// Lenient readers for loosely typed JSON values.
abstract final class LenientJson {
  static String? string(dynamic v) => v?.toString();

  static int? integer(dynamic v) => switch (v) {
    int() => v,
    double() => v.toInt(),
    String() => int.tryParse(v.trim()),
    bool() => v ? 1 : 0,
    _ => null,
  };

  static bool? boolean(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      return switch (v.trim().toLowerCase()) {
        'true' || '1' => true,
        'false' || '0' => false,
        _ => null,
      };
    }
    return null;
  }

  static Map<String, dynamic>? map(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : null;

  /// Maps a raw list into model objects, skipping junk entries silently.
  /// Null stays null (key absent); a non-list becomes an empty list.
  static List<T>? list<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null) return null;
    if (raw is! List) return <T>[];
    return [
      for (final e in raw)
        if (map(e) case final m?) fromJson(m),
    ];
  }

  /// Like [list], but plain non-blank strings are accepted too and turned
  /// into items by [fromString] (image URLs, for instance).
  static List<T>? listOrStrings<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
    T Function(String) fromString,
  ) {
    if (raw == null) return null;
    if (raw is! List) return <T>[];
    return [
      for (final e in raw)
        if (map(e) case final m?)
          fromJson(m)
        else if (e is String && e.trim().isNotEmpty)
          fromString(e.trim()),
    ];
  }
}
