import 'package:by3ly/core/general_models/json_value.dart';

import 'compare_json.dart';

/// Response of `compareProducts`.
///
/// `data` arrives in several shapes, all accepted: a bare list of products,
/// `{products: [...]}`, `{data: [...]}` or `{data: {products: [...]}}`.
class CompareModel {
  const CompareModel({this.status, this.message, this.products = const []});

  factory CompareModel.fromJson(Map<String, dynamic> json) => CompareModel(
    status: readBool(json['status']),
    message: readString(json['message']),
    products: readList(_productsOf(json['data']), CompareProduct.fromJson),
  );

  final bool? status;
  final String? message;
  final List<CompareProduct> products;

  bool get isSuccess => status == true;

  static dynamic _productsOf(dynamic data) {
    if (data is List) return data;
    final map = readMap(data);
    if (map == null) return null;
    final inner = map['products'] ?? map['data'];
    return inner is List ? inner : readMap(inner)?['products'];
  }
}

/// One product of the comparison. Display values are already normalised:
/// blank text is null, and fields the backend sends under several keys
/// (`desc`/`description`, `date`/`created_at`, ...) are merged.
class CompareProduct {
  const CompareProduct({
    required this.id,
    this.name,
    this.description,
    this.image,
    this.price,
    this.oldPrice,
    this.finalPrice,
    this.discount,
    this.currency,
    this.type,
    this.model,
    this.marka,
    this.location,
    this.subCategory,
    this.furnishing,
    this.rate,
    this.reviewsCount,
    this.views,
    this.commentsCount,
    this.isNegotiable,
    this.isUrgent,
    this.isFavourite = false,
    this.status,
    this.date,
    this.seller,
  });

  factory CompareProduct.fromJson(Map<String, dynamic> json) {
    final seller = readMap(json['seller']);
    return CompareProduct(
      id: readInt(json['id']),
      name: readText(json['name']),
      description: readFirstText([json['desc'], json['description']]),
      image: readText(json['image']),
      price: readFirstText([json['price'], json['final_price']]),
      oldPrice: readFirstText([json['old_price'], json['oldPrice']]),
      finalPrice: jsonDouble(json['final_price']),
      discount: readInt(json['discount']),
      currency: readText(json['currency']),
      type: readFirstText([
        json['type'],
        json['listing_type_label'],
        json['listing_type'],
      ]),
      model: readText(json['model']),
      marka: readText(json['marka']),
      location: readText(json['location']),
      subCategory: readText(json['sub_category']),
      furnishing: readFirstText([json['furnishing_label'], json['furnishing']]),
      rate: readText(json['rate']),
      reviewsCount: readInt(json['reviews_count']),
      views: readInt(json['views']),
      commentsCount: readInt(json['countCommenets']),
      isNegotiable: readBool(json['is_negotiable']),
      isUrgent: readBool(json['is_urgent']),
      isFavourite: readBool(json['isFavourite']) ?? false,
      status: readInt(json['status']),
      date: readFirstText([json['date'], json['created_at']]),
      seller: seller == null ? null : CompareSeller.fromJson(seller),
    );
  }

  final int? id;
  final String? name;
  final String? description;
  final String? image;
  final String? price;
  final String? oldPrice;
  final double? finalPrice;

  /// Discount amount, not a percentage.
  final int? discount;
  final String? currency;
  final String? type;
  final String? model;
  final String? marka;
  final String? location;
  final String? subCategory;
  final String? furnishing;
  final String? rate;
  final int? reviewsCount;
  final int? views;
  final int? commentsCount;
  final bool? isNegotiable;
  final bool? isUrgent;
  final bool isFavourite;

  /// Listing status; see `isFeatured` in the shared product badges.
  final int? status;
  final String? date;
  final CompareSeller? seller;
}

/// Seller snapshot embedded in a [CompareProduct].
class CompareSeller {
  const CompareSeller({this.id, this.name, this.rating, this.reviewsCount});

  factory CompareSeller.fromJson(Map<String, dynamic> json) => CompareSeller(
    id: readInt(json['id']),
    name: readText(json['name']),
    rating: readInt(json['rating']),
    reviewsCount: readInt(json['reviews_count']),
  );

  final int? id;
  final String? name;
  final int? rating;
  final int? reviewsCount;
}
