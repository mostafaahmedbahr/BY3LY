/// Lenient JSON readers for the location endpoints. The backend may send ids
/// as `int`, `double` or `String`, flags as `bool`, `0/1` or `"true"`, and an
/// empty object as `[]` (Laravel), so every value is normalised here.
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
