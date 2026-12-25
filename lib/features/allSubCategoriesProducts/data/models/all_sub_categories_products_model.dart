import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/features/productsFilter/data/models/filterable_product.dart';

/// Response of `EndPoints.productBySubCategory`.
class AllSubCategoriesProductsModel {
  const AllSubCategoriesProductsModel({this.status, this.message, this.data});

  factory AllSubCategoriesProductsModel.fromJson(Map<String, dynamic> json) =>
      AllSubCategoriesProductsModel(
        status: jsonBool(json['status']),
        message: jsonString(json['message']),
        data: switch (jsonMap(json['data'])) {
          final data? => SubCategoryProductsData.fromJson(data),
          null => null,
        },
      );

  final bool? status;
  final String? message;
  final SubCategoryProductsData? data;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class SubCategoryProductsData {
  const SubCategoryProductsData({this.products = const [], this.pagination});

  factory SubCategoryProductsData.fromJson(Map<String, dynamic> json) =>
      SubCategoryProductsData(
        products:
            jsonList(json['products'], SubCategoryProduct.fromJson) ?? const [],
        pagination: switch (jsonMap(json['pagination'])) {
          final pagination? => ProductsPagination.fromJson(pagination),
          null => null,
        },
      );

  final List<SubCategoryProduct> products;

  /// Null when the endpoint ignores `page` and returns everything at once.
  final ProductsPagination? pagination;

  Map<String, dynamic> toJson() => {
    'products': [for (final p in products) p.toJson()],
    if (pagination != null) 'pagination': pagination!.toJson(),
  };
}

/// Laravel-style pagination block. The API may send `last_page` or
/// `total_pages`, or only `total` and `per_page`.
class ProductsPagination {
  const ProductsPagination({
    this.currentPage,
    this.lastPage,
    this.totalPages,
    this.perPage,
    this.total,
  });

  factory ProductsPagination.fromJson(Map<String, dynamic> json) =>
      ProductsPagination(
        currentPage: jsonInt(json['current_page']),
        lastPage: jsonInt(json['last_page']),
        totalPages: jsonInt(json['total_pages']),
        perPage: jsonInt(json['per_page']),
        total: jsonInt(json['total']),
      );

  final int? currentPage;
  final int? lastPage;
  final int? totalPages;
  final int? perPage;
  final int? total;

  /// The last page number from whichever keys the backend sent, or
  /// [fallback] when it sent none of them.
  int lastPageOr(int fallback) {
    final explicit = lastPage ?? totalPages;
    if (explicit != null) return explicit;
    final size = perPage ?? 0;
    if (total == null || size <= 0) return fallback;
    return (total! / size).ceil();
  }

  Map<String, dynamic> toJson() => {
    'current_page': currentPage,
    'last_page': lastPage,
    'total_pages': totalPages,
    'per_page': perPage,
    'total': total,
  };
}

class SubCategoryProduct implements FilterableProduct {
  const SubCategoryProduct({
    this.id,
    this.name,
    this.desc,
    this.price,
    this.discount,
    this.finalPrice,
    this.oldPrice,
    this.currency,
    this.listingType,
    this.listingTypeLabel,
    this.furnishing,
    this.furnishingLabel,
    this.seller,
    this.image,
    this.location,
    this.cityId,
    this.centerId,
    this.categoryId,
    this.categoryType,
    this.subCategoryId,
    this.subCategory,
    this.date,
    this.images = const [],
    this.rate,
    this.countComments,
    this.comments = const [],
    this.reviews = const [],
    this.reviewsCount,
    this.isFavourite = false,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
    this.shippingType,
    this.condition,
    this.isUrgent = false,
    this.status,
    this.views,
  });

  factory SubCategoryProduct.fromJson(Map<String, dynamic> json) =>
      SubCategoryProduct(
        id: jsonInt(json['id']),
        name: jsonString(json['name']),
        desc: jsonString(json['desc']),
        price: jsonString(json['price']),
        discount: jsonInt(json['discount']),
        finalPrice: jsonDouble(json['final_price']),
        oldPrice: jsonString(json['old_price']),
        currency: jsonString(json['currency']),
        listingType: jsonString(json['listing_type']),
        listingTypeLabel: jsonString(json['listing_type_label']),
        furnishing: jsonString(json['furnishing']),
        furnishingLabel: jsonString(json['furnishing_label']),
        seller: switch (jsonMap(json['seller'])) {
          final seller? => ProductSeller.fromJson(seller),
          null => null,
        },
        image: jsonString(json['image']),
        location: jsonString(json['location']),
        cityId: jsonInt(json['city_id']),
        centerId: jsonInt(json['center_id']),
        categoryId: jsonInt(json['category_id']),
        categoryType: jsonString(json['category_type']),
        subCategoryId: jsonInt(json['sub_category_id']),
        subCategory: jsonString(json['sub_category']),
        date: jsonString(json['date']),
        images: _rawList(json['images']),
        rate: jsonString(json['rate']),
        countComments: jsonInt(json['countCommenets']),
        comments: _rawList(json['commenets']),
        reviews: _rawList(json['reviews']),
        reviewsCount: jsonInt(json['reviews_count']),
        isFavourite: jsonBool(json['isFavourite']) ?? false,
        model: jsonString(json['model']),
        marka: jsonString(json['marka']),
        type: jsonString(json['type']),
        createdAt: jsonString(json['created_at']),
        shippingType: jsonString(json['shipping_type']),
        condition: jsonString(json['condition']),
        isUrgent: jsonBool(json['is_urgent']) ?? false,
        status: jsonInt(json['status']),
        views: jsonInt(json['views']),
      );

  final int? id;
  @override
  final String? name;
  @override
  final String? desc;
  @override
  final String? price;

  /// Discount amount, not a percentage.
  final int? discount;
  final double? finalPrice;
  final String? oldPrice;
  final String? currency;
  final String? listingType;
  final String? listingTypeLabel;
  final String? furnishing;
  final String? furnishingLabel;
  final ProductSeller? seller;
  final String? image;
  @override
  final String? location;
  @override
  final int? cityId;
  @override
  final int? centerId;
  @override
  final int? categoryId;
  final String? categoryType;
  @override
  final int? subCategoryId;
  final String? subCategory;
  final String? date;
  final List<dynamic> images;
  final String? rate;
  final int? countComments;
  final List<dynamic> comments;
  final List<dynamic> reviews;
  final int? reviewsCount;
  final bool isFavourite;
  final String? model;
  final String? marka;
  @override
  final String? type;
  final String? createdAt;
  @override
  final String? shippingType;
  @override
  final String? condition;
  final bool isUrgent;
  final int? status;
  final int? views;

  static List<dynamic> _rawList(Object? value) =>
      value is List ? List<dynamic>.unmodifiable(value) : const [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'desc': desc,
    'price': price,
    'discount': discount,
    'final_price': finalPrice,
    'old_price': oldPrice,
    'currency': currency,
    'listing_type': listingType,
    'listing_type_label': listingTypeLabel,
    'furnishing': furnishing,
    'furnishing_label': furnishingLabel,
    if (seller != null) 'seller': seller!.toJson(),
    'image': image,
    'location': location,
    'city_id': cityId,
    'center_id': centerId,
    'category_id': categoryId,
    'category_type': categoryType,
    'sub_category_id': subCategoryId,
    'sub_category': subCategory,
    'date': date,
    'images': images,
    'rate': rate,
    'countCommenets': countComments,
    'commenets': comments,
    'reviews': reviews,
    'reviews_count': reviewsCount,
    'isFavourite': isFavourite,
    'model': model,
    'marka': marka,
    'type': type,
    'created_at': createdAt,
    'shipping_type': shippingType,
    'condition': condition,
    'is_urgent': isUrgent,
    'status': status,
    'views': views,
  };
}

class ProductSeller {
  const ProductSeller({
    this.id,
    this.name,
    this.image,
    this.phone,
    this.rating,
    this.reviewsCount,
  });

  factory ProductSeller.fromJson(Map<String, dynamic> json) => ProductSeller(
    id: jsonInt(json['id']),
    name: jsonString(json['name']),
    image: jsonString(json['image']),
    phone: jsonString(json['phone']),
    rating: double.tryParse(jsonString(json['rating']) ?? ''),
    reviewsCount: jsonInt(json['reviews_count']),
  );

  final int? id;
  final String? name;
  final String? image;
  final String? phone;
  final double? rating;
  final int? reviewsCount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'phone': phone,
    'rating': rating,
    'reviews_count': reviewsCount,
  };
}
