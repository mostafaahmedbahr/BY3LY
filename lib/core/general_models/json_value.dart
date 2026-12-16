/// Lenient readers for API values: the single source for JSON parsing in
/// every model.
///
/// The backend is inconsistent about types: the same key may arrive as a
/// `bool`, a number or a `String` depending on the endpoint, so every model
/// reads its fields through these helpers instead of keeping its own copies.
library;

/// `int`, any `num`, `bool` (1/0) or a numeric string (`"12"`, `" 12 "`,
/// `"12.0"`). Anything else is `null`.
int? jsonInt(Object? value) {
  switch (value) {
    case null:
      return null;
    case int():
      return value;
    case num():
      return value.toInt();
    case bool():
      return value ? 1 : 0;
  }
  final text = value.toString().trim();
  return int.tryParse(text) ?? double.tryParse(text)?.toInt();
}

/// Any `num` or a numeric string. Anything else is `null`.
double? jsonDouble(Object? value) => switch (value) {
  null => null,
  num() => value.toDouble(),
  _ => double.tryParse(value.toString().trim()),
};

/// `bool`, a number (non-zero is `true`) or `"true"`/`"false"`/`"1"`/`"0"`.
bool? jsonBool(Object? value) {
  switch (value) {
    case null:
      return null;
    case bool():
      return value;
    case num():
      return value != 0;
  }
  return switch (value.toString().trim().toLowerCase()) {
    'true' || '1' => true,
    'false' || '0' => false,
    _ => null,
  };
}

String? jsonString(Object? value) => value?.toString();

/// Laravel serialises an empty object as `[]`, so a nested object may arrive
/// as a List: anything that is not a map reads as `null`.
Map<String, dynamic>? jsonMap(Object? value) => switch (value) {
  Map<String, dynamic>() => value,
  Map() => Map<String, dynamic>.from(value),
  _ => null,
};

/// Parses a JSON array of objects, skipping entries that are not objects.
/// A value that is not a list reads as `null`.
List<T>? jsonList<T>(
  Object? value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (value is! List) return null;
  return [
    for (final item in value)
      if (jsonMap(item) case final map?) fromJson(map),
  ];
}

/// Like [jsonList], but plain non-blank strings are accepted too and turned
/// into items by [fromString] (image URLs, for instance). A missing value
/// stays `null`; a value that is not a list reads as an empty list.
List<T>? jsonListOrStrings<T>(
  Object? value,
  T Function(Map<String, dynamic> json) fromJson,
  T Function(String text) fromString,
) {
  if (value == null) return null;
  if (value is! List) return <T>[];
  return [
    for (final item in value)
      if (jsonMap(item) case final map?)
        fromJson(map)
      else if (item is String && item.trim().isNotEmpty)
        fromString(item.trim()),
  ];
}
