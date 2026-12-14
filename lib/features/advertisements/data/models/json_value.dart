/// Lenient readers for API values.
///
/// The backend is inconsistent about types: the same key may arrive as a
/// `bool`, a number or a `String` depending on the endpoint, so every model
/// in this feature reads its fields through these helpers.
library;

int? jsonInt(Object? value) => switch (value) {
  null => null,
  int() => value,
  num() => value.toInt(),
  bool() => value ? 1 : 0,
  _ => int.tryParse(value.toString().trim()),
};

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

Map<String, dynamic>? jsonMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

/// Parses a JSON array of objects, skipping entries that are not objects.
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
