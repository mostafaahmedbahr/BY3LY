import 'package:by3ly/core/general_models/json_value.dart';

/// Response of the "my ads" endpoint.
class MyAdsDataModel {
  MyAdsDataModel({this.status, this.message, this.data});

  MyAdsDataModel.fromJson(Map<String, dynamic> json)
    : status = jsonBool(json['status']),
      message = jsonString(json['message']),
      data = switch (jsonMap(json['data'])) {
        final map? => MyAdsData.fromJson(map),
        null => null,
      };

  final bool? status;
  final String? message;
  final MyAdsData? data;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class MyAdsData {
  MyAdsData({this.ads, this.pagination});

  MyAdsData.fromJson(Map<String, dynamic> json)
    : ads = jsonList(json['ads'], Ads.fromJson),
      pagination = switch (jsonMap(json['pagination'])) {
        final map? => Pagination.fromJson(map),
        null => null,
      };

  final List<Ads>? ads;

  /// Missing when the backend ignores `page`; the cubit then paginates the
  /// returned list locally.
  final Pagination? pagination;

  Map<String, dynamic> toJson() => {
    if (ads != null) 'ads': [for (final ad in ads!) ad.toJson()],
    if (pagination != null) 'pagination': pagination!.toJson(),
  };
}

/// Laravel-style pagination block returned by paginated endpoints.
class Pagination {
  Pagination({
    this.currentPage,
    this.lastPage,
    this.totalPages,
    this.perPage,
    this.total,
  });

  Pagination.fromJson(Map<String, dynamic> json)
    : currentPage = jsonInt(json['current_page']),
      lastPage = jsonInt(json['last_page']),
      totalPages = jsonInt(json['total_pages']),
      perPage = jsonInt(json['per_page']),
      total = jsonInt(json['total']);

  final int? currentPage;

  /// Laravel uses `last_page`; this API returns `total_pages`. Both are read.
  final int? lastPage;
  final int? totalPages;
  final int? perPage;
  final int? total;

  /// Last page number regardless of which key the backend used, derived
  /// from [total] / [perPage] as a last resort.
  int? get resolvedLastPage {
    final explicit = lastPage ?? totalPages;
    if (explicit != null) return explicit;
    final size = perPage ?? 0;
    if (total == null || size <= 0) return null;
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

/// One of the seller's own ads.
class Ads {
  Ads({
    this.id,
    this.name,
    this.desc,
    this.description,
    this.discount,
    this.finalPrice,
    this.isNegotiable,
    this.isUrgent,
    this.status,
    this.isPaused,
    this.isExpired,
    this.price,
    this.oldPrice,
    this.currency,
    this.shippingType,
    this.shippingTypeLabel,
    this.condition,
    this.conditionLabel,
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
    this.images,
    this.rate,
    this.countCommenets,
    this.commenets,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
    this.views,
  });

  Ads.fromJson(Map<String, dynamic> json)
    : id = jsonInt(json['id']),
      name = jsonString(json['name']),
      desc = jsonString(json['desc']),
      description = jsonString(json['description']),
      discount = jsonInt(json['discount']),
      finalPrice = jsonDouble(json['final_price']),
      isNegotiable = jsonBool(json['is_negotiable']),
      isUrgent = jsonBool(json['is_urgent']),
      status = jsonInt(json['status']),
      isPaused = jsonBool(json['is_paused']),
      isExpired = jsonBool(json['is_expired']),
      price = jsonString(json['price']),
      oldPrice = json['old_price'],
      currency = jsonString(json['currency']),
      shippingType = json['shipping_type'],
      shippingTypeLabel = json['shipping_type_label'],
      condition = json['condition'],
      conditionLabel = json['condition_label'],
      listingType = jsonString(json['listing_type']),
      listingTypeLabel = jsonString(json['listing_type_label']),
      furnishing = json['furnishing'],
      furnishingLabel = json['furnishing_label'],
      seller = switch (jsonMap(json['seller'])) {
        final map? => Seller.fromJson(map),
        null => null,
      },
      image = jsonString(json['image']),
      location = json['location'],
      cityId = json['city_id'],
      centerId = json['center_id'],
      categoryId = jsonInt(json['category_id']),
      categoryType = jsonString(json['category_type']),
      subCategoryId = jsonInt(json['sub_category_id']),
      subCategory = jsonString(json['sub_category']),
      date = jsonString(json['date']),
      images = jsonList(json['images'], Images.fromJson),
      rate = jsonInt(json['rate']),
      countCommenets = jsonInt(json['countCommenets']),
      commenets = jsonList(json['commenets'], AdReview.fromJson),
      reviews = jsonList(json['reviews'], AdReview.fromJson),
      reviewsCount = jsonInt(json['reviews_count']),
      isFavourite = jsonBool(json['isFavourite']),
      model = jsonString(json['model']),
      marka = jsonString(json['marka']),
      type = jsonString(json['type']),
      createdAt = jsonString(json['created_at']),
      views = jsonInt(json['views']);

  final int? id;
  final String? name;
  final String? desc;
  final String? description;
  final int? discount;
  final double? finalPrice;
  final bool? isNegotiable;
  final bool? isUrgent;
  final int? status;

  /// Backend rule: `true` means paused (غير نشط), anything else is active.
  /// Mutable so a pause/resume result can update the cached ad in place.
  bool? isPaused;

  /// True once the publishing period ended: the ad must be republished.
  final bool? isExpired;

  final String? price;
  final dynamic oldPrice;
  final String? currency;
  final dynamic shippingType;
  final dynamic shippingTypeLabel;
  final dynamic condition;
  final dynamic conditionLabel;
  final String? listingType;
  final String? listingTypeLabel;
  final dynamic furnishing;
  final dynamic furnishingLabel;
  final Seller? seller;
  final String? image;
  final dynamic location;
  final dynamic cityId;
  final dynamic centerId;
  final int? categoryId;
  final String? categoryType;
  final int? subCategoryId;
  final String? subCategory;
  final String? date;
  final List<Images>? images;
  final int? rate;
  final int? countCommenets;
  final List<AdReview>? commenets;
  final List<AdReview>? reviews;
  final int? reviewsCount;
  final bool? isFavourite;
  final String? model;
  final String? marka;
  final String? type;
  final String? createdAt;
  final int? views;

  /// Visible to other users.
  bool get isActive => isPaused != true && isExpired != true;

  /// Image URLs for the gallery, falling back to the cover [image].
  List<String> get galleryUrls {
    final urls = [
      for (final img in images ?? const <Images>[])
        if (img.image?.trim() case final url? when url.isNotEmpty) url,
    ];
    final cover = image?.trim() ?? '';
    if (urls.isEmpty && cover.isNotEmpty) urls.add(cover);
    return urls;
  }

  /// The short `desc` when present, otherwise the long `description`.
  String get displayDescription {
    final short = desc?.trim() ?? '';
    return short.isNotEmpty ? desc! : (description ?? '');
  }

  /// Trimmed location, or null when the backend sent none.
  String? get locationText {
    final text = location?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// "type  •  model", skipping the empty parts.
  String get typeAndModel => [
    type,
    model,
  ].where((part) => part?.trim().isNotEmpty ?? false).join('  •  ');

  bool matchesQuery(String lowerCaseQuery) =>
      (name ?? '').toLowerCase().contains(lowerCaseQuery) ||
      (desc ?? '').toLowerCase().contains(lowerCaseQuery);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'desc': desc,
    'description': description,
    'discount': discount,
    'final_price': finalPrice,
    'is_negotiable': isNegotiable,
    'is_urgent': isUrgent,
    'status': status,
    'is_paused': isPaused,
    'is_expired': isExpired,
    'price': price,
    'old_price': oldPrice,
    'currency': currency,
    'shipping_type': shippingType,
    'shipping_type_label': shippingTypeLabel,
    'condition': condition,
    'condition_label': conditionLabel,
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
    if (images != null) 'images': [for (final img in images!) img.toJson()],
    'rate': rate,
    'countCommenets': countCommenets,
    if (commenets != null)
      'commenets': [for (final c in commenets!) c.toJson()],
    if (reviews != null) 'reviews': [for (final r in reviews!) r.toJson()],
    'reviews_count': reviewsCount,
    'isFavourite': isFavourite,
    'model': model,
    'marka': marka,
    'type': type,
    'created_at': createdAt,
    'views': views,
  };
}

/// A comment or review left on an ad; both lists share the same shape.
class AdReview {
  AdReview({
    this.id,
    this.rate,
    this.commenet,
    this.user,
    this.userId,
    this.userImage,
    this.createdAt,
    this.timeAgo,
  });

  AdReview.fromJson(Map<String, dynamic> json)
    : id = jsonInt(json['id']),
      rate = jsonInt(json['rate']),
      commenet = jsonString(json['commenet']),
      user = jsonString(json['user']),
      userId = jsonInt(json['user_id']),
      userImage = jsonString(json['user_image']),
      createdAt = jsonString(json['created_at']),
      timeAgo = jsonString(json['time_ago']);

  final int? id;
  final int? rate;
  final String? commenet;
  final String? user;
  final int? userId;
  final String? userImage;
  final String? createdAt;
  final String? timeAgo;

  Map<String, dynamic> toJson() => {
    'id': id,
    'rate': rate,
    'commenet': commenet,
    'user': user,
    'user_id': userId,
    'user_image': userImage,
    'created_at': createdAt,
    'time_ago': timeAgo,
  };
}

class Images {
  Images({this.id, this.image});

  Images.fromJson(Map<String, dynamic> json)
    : id = jsonInt(json['id']),
      image = jsonString(json['image']);

  final int? id;
  final String? image;

  Map<String, dynamic> toJson() => {'id': id, 'image': image};
}

class Seller {
  Seller({
    this.id,
    this.name,
    this.image,
    this.phone,
    this.rating,
    this.reviewsCount,
  });

  Seller.fromJson(Map<String, dynamic> json)
    : id = jsonInt(json['id']),
      name = jsonString(json['name']),
      image = jsonString(json['image']),
      phone = jsonString(json['phone']),
      rating = jsonInt(json['rating']),
      reviewsCount = jsonInt(json['reviews_count']);

  final int? id;
  final String? name;
  final String? image;
  final String? phone;
  final int? rating;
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
