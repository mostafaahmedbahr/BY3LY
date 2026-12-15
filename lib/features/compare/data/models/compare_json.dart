/// Lenient JSON readers for the compare endpoint. The backend may send ids
/// as `int`, `double` or `String`, flags as `bool`, `0/1` or `"true"`, prices
/// as numbers or strings, and an empty object as `[]` (Laravel), so every
/// value is normalised here.
library;

int? readInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool? readBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

String? readString(dynamic value) => value?.toString();

/// Trimmed text, or null when the value is missing or blank. Whole numbers
/// lose their trailing `.0` (`1500.0` → `"1500"`).
String? readText(dynamic value) {
  if (value == null) return null;
  if (value is double && value == value.truncateToDouble()) {
    return value.toInt().toString();
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// The first of [values] that [readText] turns into text.
String? readFirstText(List<dynamic> values) {
  for (final value in values) {
    final text = readText(value);
    if (text != null) return text;
  }
  return null;
}

Map<String, dynamic>? readMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

/// Parses every map in [value] with [fromJson]; anything else is skipped.
List<T> readList<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (value is! List) return const [];
  return value
      .map(readMap)
      .whereType<Map<String, dynamic>>()
      .map(fromJson)
      .toList(growable: false);
}
