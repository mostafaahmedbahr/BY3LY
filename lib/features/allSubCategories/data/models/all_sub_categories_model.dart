import 'package:by3ly/core/general_models/json_value.dart';

/// GET getSubCategories?category_id={id} →
/// `{ status, message, data: { subCategories: [...] } }`
///
/// Parsing is lenient (see `json_value.dart`): the API may send numeric or
/// boolean fields as strings depending on the environment.
class AllSubCategoriesModel {
  const AllSubCategoriesModel({
    this.status,
    this.message,
    this.subCategories = const [],
  });

  factory AllSubCategoriesModel.fromJson(Map<String, dynamic> json) =>
      AllSubCategoriesModel(
        status: jsonBool(json['status']),
        message: jsonString(json['message']),
        subCategories:
            jsonList(
              jsonMap(json['data'])?['subCategories'],
              SubCategory.fromJson,
            ) ??
            const [],
      );

  final bool? status;
  final String? message;
  final List<SubCategory> subCategories;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': {'subCategories': subCategories.map((e) => e.toJson()).toList()},
  };
}

/// A sub-section of a main category, with the number of products in it.
class SubCategory {
  const SubCategory({
    this.id,
    this.name,
    this.image,
    this.productsCount = 0,
    this.isAvailable = true,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) => SubCategory(
    id: jsonInt(json['id']),
    name: jsonString(json['name']),
    image: jsonString(json['image']),
    productsCount: jsonInt(json['products_count']) ?? 0,
    // A missing or unreadable `is_available` keeps the section available,
    // so older API responses without the key still work.
    isAvailable: jsonBool(json['is_available']) ?? true,
  );

  final int? id;
  final String? name;
  final String? image;
  final int productsCount;

  /// False when the backend locks the section (`is_available: 0`).
  final bool isAvailable;

  bool get hasProducts => productsCount > 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'products_count': productsCount,
    'is_available': isAvailable ? 1 : 0,
  };
}
