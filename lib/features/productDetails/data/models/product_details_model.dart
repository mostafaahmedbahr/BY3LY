// Safe parsing helpers: the API sends ids, counts and flags as int, String
// or bool depending on the endpoint, so every scalar is normalised before it
// reaches a typed field. One malformed entry must never take the whole
// response down.
int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  final text = value.toString().trim();
  return int.tryParse(text) ?? double.tryParse(text)?.toInt();
}

bool? _asBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

String? _asString(dynamic value) => value?.toString();

Map<String, dynamic>? _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

/// Every map entry of [raw] parsed with [fromJson]; anything else is skipped.
List<T>? _asList<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return null;
  return raw
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

/// `GET productDetials` envelope. The product sits at `data.product`.
class ProductDetailsModel {
  bool? status;
  String? message;
  ProductDetailsData? data;

  ProductDetailsModel({this.status, this.message, this.data});

  ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json['status']);
    message = _asString(json['message']);
    final raw = _asMap(json['data']);
    data = raw == null ? null : ProductDetailsData.fromJson(raw);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['status'] = status;
    jsonData['message'] = message;
    if (data != null) {
      jsonData['data'] = data?.toJson();
    }
    return jsonData;
  }
}

/// The product plus the product lists shown around it.
class ProductDetailsData {
  Product? product;
  List<RelatedProduct>? relatedProducts;
  List<RelatedProduct>? similarProducts;
  List<RelatedProduct>? sponsoredProducts;
  List<ProductBanner>? banners;

  ProductDetailsData({
    this.product,
    this.relatedProducts,
    this.similarProducts,
    this.sponsoredProducts,
    this.banners,
  });

  ProductDetailsData.fromJson(Map<String, dynamic> json) {
    final rawProduct = _asMap(json['product']);
    product = rawProduct == null ? null : Product.fromJson(rawProduct);
    relatedProducts = _asList(json['relatedProducts'], RelatedProduct.fromJson);
    similarProducts = _asList(json['similarProducts'], RelatedProduct.fromJson);
    sponsoredProducts = _asList(
      json['sponsoredProducts'],
      RelatedProduct.fromJson,
    );
    banners = _asList(json['banners'], ProductBanner.fromJson);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (product != null) {
      jsonData['product'] = product?.toJson();
    }
    if (relatedProducts != null) {
      jsonData['relatedProducts'] = relatedProducts
          ?.map((item) => item.toJson())
          .toList();
    }
    if (similarProducts != null) {
      jsonData['similarProducts'] = similarProducts
          ?.map((item) => item.toJson())
          .toList();
    }
    if (sponsoredProducts != null) {
      jsonData['sponsoredProducts'] = sponsoredProducts
          ?.map((item) => item.toJson())
          .toList();
    }
    if (banners != null) {
      jsonData['banners'] = banners?.map((banner) => banner.toJson()).toList();
    }
    return jsonData;
  }
}

class ProductBanner {
  int? id;
  String? image;
  String? title;

  ProductBanner({this.id, this.image, this.title});

  ProductBanner.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    image = _asString(json['image']);
    title = _asString(json['title']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['image'] = image;
    jsonData['title'] = title;
    return jsonData;
  }
}

/// A product card in the related, similar and sponsored lists.
///
/// Unlike [Product], [rate] is a String here: the API sends `"-"` for a
/// product that has no rating yet.
class RelatedProduct {
  int? id;
  String? name;
  String? desc;
  String? description;
  int? discount;
  int? finalPrice;
  bool? isNegotiable;
  bool? isUrgent;
  int? status;
  String? price;
  dynamic oldPrice;
  String? currency;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  Seller? seller;
  String? image;
  dynamic location;
  dynamic cityId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<ProductImageItem>? images;
  String? rate;
  int? commentsCount;
  List<dynamic>? comments;
  List<dynamic>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  String? createdAt;
  int? views;

  RelatedProduct({
    this.id,
    this.name,
    this.desc,
    this.description,
    this.discount,
    this.finalPrice,
    this.isNegotiable,
    this.isUrgent,
    this.status,
    this.price,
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
    this.categoryId,
    this.categoryType,
    this.subCategoryId,
    this.subCategory,
    this.date,
    this.images,
    this.rate,
    this.commentsCount,
    this.comments,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
    this.views,
  });

  RelatedProduct.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    name = _asString(json['name']);
    desc = _asString(json['desc']);
    description = _asString(json['description']);
    discount = _asInt(json['discount']);
    finalPrice = _asInt(json['final_price']);
    isNegotiable = _asBool(json['is_negotiable']);
    isUrgent = _asBool(json['is_urgent']);
    status = _asInt(json['status']);
    price = _asString(json['price']);
    oldPrice = json['old_price'];
    currency = _asString(json['currency']);
    listingType = _asString(json['listing_type']);
    listingTypeLabel = _asString(json['listing_type_label']);
    furnishing = json['furnishing'];
    furnishingLabel = json['furnishing_label'];
    final rawSeller = _asMap(json['seller']);
    seller = rawSeller == null ? null : Seller.fromJson(rawSeller);
    image = _asString(json['image']);
    location = json['location'];
    cityId = json['city_id'];
    categoryId = _asInt(json['category_id']);
    categoryType = _asString(json['category_type']);
    subCategoryId = _asInt(json['sub_category_id']);
    subCategory = _asString(json['sub_category']);
    date = _asString(json['date']);
    images = _asList(json['images'], ProductImageItem.fromJson);
    rate = _asString(json['rate']);
    // The backend spells these keys "commenets" / "countCommenets".
    commentsCount = _asInt(json['countCommenets']);
    comments = json['commenets'] is List ? json['commenets'] : [];
    reviews = json['reviews'] is List ? json['reviews'] : [];
    reviewsCount = _asInt(json['reviews_count']);
    isFavourite = _asBool(json['isFavourite']);
    model = _asString(json['model']);
    marka = _asString(json['marka']);
    type = _asString(json['type']);
    createdAt = _asString(json['created_at']);
    views = _asInt(json['views']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['name'] = name;
    jsonData['desc'] = desc;
    jsonData['description'] = description;
    jsonData['discount'] = discount;
    jsonData['final_price'] = finalPrice;
    jsonData['is_negotiable'] = isNegotiable;
    jsonData['is_urgent'] = isUrgent;
    jsonData['status'] = status;
    jsonData['price'] = price;
    jsonData['old_price'] = oldPrice;
    jsonData['currency'] = currency;
    jsonData['listing_type'] = listingType;
    jsonData['listing_type_label'] = listingTypeLabel;
    jsonData['furnishing'] = furnishing;
    jsonData['furnishing_label'] = furnishingLabel;
    if (seller != null) {
      jsonData['seller'] = seller?.toJson();
    }
    jsonData['image'] = image;
    jsonData['location'] = location;
    jsonData['city_id'] = cityId;
    jsonData['category_id'] = categoryId;
    jsonData['category_type'] = categoryType;
    jsonData['sub_category_id'] = subCategoryId;
    jsonData['sub_category'] = subCategory;
    jsonData['date'] = date;
    if (images != null) {
      jsonData['images'] = images?.map((image) => image.toJson()).toList();
    }
    jsonData['rate'] = rate;
    jsonData['countCommenets'] = commentsCount;
    if (comments != null) {
      jsonData['commenets'] = comments;
    }
    if (reviews != null) {
      jsonData['reviews'] = reviews;
    }
    jsonData['reviews_count'] = reviewsCount;
    jsonData['isFavourite'] = isFavourite;
    jsonData['model'] = model;
    jsonData['marka'] = marka;
    jsonData['type'] = type;
    jsonData['created_at'] = createdAt;
    jsonData['views'] = views;
    return jsonData;
  }
}

/// The product shown on the details page.
class Product {
  int? id;
  String? name;
  String? desc;
  String? description;
  int? discount;
  int? finalPrice;
  bool? isNegotiable;
  bool? isUrgent;
  int? status;
  String? price;
  dynamic oldPrice;
  String? currency;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  Seller? seller;
  String? image;
  dynamic location;
  dynamic cityId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<ProductImageItem>? images;
  int? rate;
  int? commentsCount;
  List<ProductReview>? comments;
  List<ProductReview>? reviews;
  int? reviewsCount;
  bool? isFavourite;

  /// True while the seller has hidden the ad. Updated locally after a
  /// pause / resume so the page needs no reload.
  bool? isPaused;
  String? model;
  String? marka;
  String? type;
  String? createdAt;
  int? views;
  List<dynamic>? specifications;
  ProductMap? map;
  List<String>? safetyTips;

  Product({
    this.id,
    this.name,
    this.desc,
    this.description,
    this.discount,
    this.finalPrice,
    this.isNegotiable,
    this.isUrgent,
    this.status,
    this.price,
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
    this.categoryId,
    this.categoryType,
    this.subCategoryId,
    this.subCategory,
    this.date,
    this.images,
    this.rate,
    this.commentsCount,
    this.comments,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.isPaused,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
    this.views,
    this.specifications,
    this.map,
    this.safetyTips,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    name = _asString(json['name']);
    desc = _asString(json['desc']);
    description = _asString(json['description']);
    discount = _asInt(json['discount']);
    finalPrice = _asInt(json['final_price']);
    isNegotiable = _asBool(json['is_negotiable']);
    isUrgent = _asBool(json['is_urgent']);
    status = _asInt(json['status']);
    price = _asString(json['price']);
    oldPrice = json['old_price'];
    currency = _asString(json['currency']);
    listingType = _asString(json['listing_type']);
    listingTypeLabel = _asString(json['listing_type_label']);
    furnishing = json['furnishing'];
    furnishingLabel = json['furnishing_label'];
    final rawSeller = _asMap(json['seller']);
    seller = rawSeller == null ? null : Seller.fromJson(rawSeller);
    image = _asString(json['image']);
    location = json['location'];
    cityId = json['city_id'];
    categoryId = _asInt(json['category_id']);
    categoryType = _asString(json['category_type']);
    subCategoryId = _asInt(json['sub_category_id']);
    subCategory = _asString(json['sub_category']);
    date = _asString(json['date']);
    images = _asList(json['images'], ProductImageItem.fromJson);
    rate = _asInt(json['rate']);
    // The backend spells these keys "commenets" / "countCommenets".
    commentsCount = _asInt(json['countCommenets']);
    comments = _asList(json['commenets'], ProductReview.fromJson);
    reviews = _asList(json['reviews'], ProductReview.fromJson);
    reviewsCount = _asInt(json['reviews_count']);
    isFavourite = _asBool(json['isFavourite']);
    isPaused = _asBool(json['is_paused']);
    model = _asString(json['model']);
    marka = _asString(json['marka']);
    type = _asString(json['type']);
    createdAt = _asString(json['created_at']);
    views = _asInt(json['views']);
    specifications = json['specifications'] is List
        ? List<dynamic>.from(json['specifications'])
        : [];
    final rawMap = _asMap(json['map']);
    map = rawMap == null ? null : ProductMap.fromJson(rawMap);
    final rawTips = json['safety_tips'];
    safetyTips = rawTips is List
        ? rawTips.map((tip) => tip.toString()).toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['name'] = name;
    jsonData['desc'] = desc;
    jsonData['description'] = description;
    jsonData['discount'] = discount;
    jsonData['final_price'] = finalPrice;
    jsonData['is_negotiable'] = isNegotiable;
    jsonData['is_urgent'] = isUrgent;
    jsonData['status'] = status;
    jsonData['price'] = price;
    jsonData['old_price'] = oldPrice;
    jsonData['currency'] = currency;
    jsonData['listing_type'] = listingType;
    jsonData['listing_type_label'] = listingTypeLabel;
    jsonData['furnishing'] = furnishing;
    jsonData['furnishing_label'] = furnishingLabel;
    if (seller != null) {
      jsonData['seller'] = seller?.toJson();
    }
    jsonData['image'] = image;
    jsonData['location'] = location;
    jsonData['city_id'] = cityId;
    jsonData['category_id'] = categoryId;
    jsonData['category_type'] = categoryType;
    jsonData['sub_category_id'] = subCategoryId;
    jsonData['sub_category'] = subCategory;
    jsonData['date'] = date;
    if (images != null) {
      jsonData['images'] = images?.map((image) => image.toJson()).toList();
    }
    jsonData['rate'] = rate;
    jsonData['countCommenets'] = commentsCount;
    if (comments != null) {
      jsonData['commenets'] = comments
          ?.map((comment) => comment.toJson())
          .toList();
    }
    if (reviews != null) {
      jsonData['reviews'] = reviews?.map((review) => review.toJson()).toList();
    }
    jsonData['reviews_count'] = reviewsCount;
    jsonData['isFavourite'] = isFavourite;
    jsonData['is_paused'] = isPaused;
    jsonData['model'] = model;
    jsonData['marka'] = marka;
    jsonData['type'] = type;
    jsonData['created_at'] = createdAt;
    jsonData['views'] = views;
    if (specifications != null) {
      jsonData['specifications'] = specifications;
    }
    if (map != null) {
      jsonData['map'] = map?.toJson();
    }
    if (safetyTips != null) {
      jsonData['safety_tips'] = safetyTips;
    }
    return jsonData;
  }
}

class ProductMap {
  dynamic address;
  dynamic latitude;
  dynamic longitude;

  ProductMap({this.address, this.latitude, this.longitude});

  ProductMap.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['address'] = address;
    jsonData['latitude'] = latitude;
    jsonData['longitude'] = longitude;
    return jsonData;
  }
}

/// A buyer's rating and comment; used for both `reviews` and `commenets`.
class ProductReview {
  int? id;
  int? rate;
  String? comment;
  String? user;
  int? userId;
  String? userImage;
  String? createdAt;
  String? timeAgo;

  ProductReview({
    this.id,
    this.rate,
    this.comment,
    this.user,
    this.userId,
    this.userImage,
    this.createdAt,
    this.timeAgo,
  });

  ProductReview.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    rate = _asInt(json['rate']);
    comment = _asString(json['commenet']);
    user = _asString(json['user']);
    userId = _asInt(json['user_id']);
    userImage = _asString(json['user_image']);
    createdAt = _asString(json['created_at']);
    timeAgo = _asString(json['time_ago']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['rate'] = rate;
    jsonData['commenet'] = comment;
    jsonData['user'] = user;
    jsonData['user_id'] = userId;
    jsonData['user_image'] = userImage;
    jsonData['created_at'] = createdAt;
    jsonData['time_ago'] = timeAgo;
    return jsonData;
  }
}

class ProductImageItem {
  int? id;
  String? image;

  ProductImageItem({this.id, this.image});

  ProductImageItem.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    image = _asString(json['image']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['image'] = image;
    return jsonData;
  }
}

class Seller {
  int? id;
  String? name;
  String? image;
  String? phone;
  int? rating;
  int? reviewsCount;

  Seller({
    this.id,
    this.name,
    this.image,
    this.phone,
    this.rating,
    this.reviewsCount,
  });

  Seller.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    name = _asString(json['name']);
    image = _asString(json['image']);
    phone = _asString(json['phone']);
    rating = _asInt(json['rating']);
    reviewsCount = _asInt(json['reviews_count']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['name'] = name;
    jsonData['image'] = image;
    jsonData['phone'] = phone;
    jsonData['rating'] = rating;
    jsonData['reviews_count'] = reviewsCount;
    return jsonData;
  }
}
