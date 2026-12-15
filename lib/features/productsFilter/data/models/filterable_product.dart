/// The product fields a [ProductsFilter] and the text query look at.
///
/// Every product list that shows the filter sheet implements it, so the
/// same matcher works for all of them.
abstract interface class FilterableProduct {
  String? get name;
  String? get desc;
  String? get type;
  String? get price;
  int? get categoryId;
  int? get subCategoryId;
  String? get shippingType;
  String? get condition;

  /// Free-text place ("governorate - center"); matched by name when the
  /// ids are missing.
  Object? get location;

  /// The API sends these as int, double or string.
  Object? get cityId;
  Object? get centerId;
}
