import 'package:by3ly/core/general_models/json_value.dart';

/// GET viewAllCategories → `{ status, message, data: { categories: [...] } }`
///
/// Parsing is lenient (see `json_value.dart`): the API may send `id`,
/// `products_count` or `status` as strings, numbers or bools depending on
/// the environment.
class AllCategoriesModel {
  const AllCategoriesModel({
    this.status,
    this.message,
    this.categories = const [],
  });

  factory AllCategoriesModel.fromJson(Map<String, dynamic> json) =>
      AllCategoriesModel(
        status: jsonBool(json['status']),
        message: jsonString(json['message']),
        categories:
            jsonList(
              jsonMap(json['data'])?['categories'],
              MainCategory.fromJson,
            ) ??
            const [],
      );

  final bool? status;
  final String? message;
  final List<MainCategory> categories;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': {'categories': categories.map((e) => e.toJson()).toList()},
  };
}

/// A top-level category shown on the "all categories" screen.
class MainCategory {
  const MainCategory({
    this.id,
    this.name,
    this.image,
    this.isAvailable = true,
    this.subCategories = const [],
  });

  factory MainCategory.fromJson(Map<String, dynamic> json) => MainCategory(
    id: jsonInt(json['id']),
    name: jsonString(json['name']),
    image: jsonString(json['image']),
    isAvailable: _readAvailability(json['is_available']),
    subCategories:
        jsonList(json['subCategories'], SubCategoryPreview.fromJson) ??
        const [],
  );

  final int? id;
  final String? name;
  final String? image;

  /// False when the backend locks the section (`is_available: 0`).
  final bool isAvailable;
  final List<SubCategoryPreview> subCategories;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'is_available': isAvailable ? 1 : 0,
    'subCategories': subCategories.map((e) => e.toJson()).toList(),
  };
}

/// The short sub-category entry nested inside a [MainCategory].
class SubCategoryPreview {
  const SubCategoryPreview({
    this.id,
    this.name,
    this.image,
    this.productsCount,
    this.isAvailable = true,
  });

  factory SubCategoryPreview.fromJson(Map<String, dynamic> json) =>
      SubCategoryPreview(
        id: jsonInt(json['id']),
        name: jsonString(json['name']),
        image: jsonString(json['image']),
        productsCount: jsonInt(json['products_count']),
        isAvailable: _readAvailability(json['is_available']),
      );

  final int? id;
  final String? name;
  final String? image;
  final int? productsCount;

  /// False when the backend locks the section (`is_available: 0`).
  final bool isAvailable;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'products_count': productsCount,
    'is_available': isAvailable ? 1 : 0,
  };
}

/// A missing or unreadable `is_available` keeps the section available, so
/// older API responses without the key still work.
bool _readAvailability(Object? value) => jsonBool(value) ?? true;
