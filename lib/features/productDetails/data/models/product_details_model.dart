import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends ids, counts and flags as int, String
// or bool depending on the endpoint, so every scalar is normalised before it
// reaches a typed field. One malformed entry must never take the whole
// response down.
/// `GET productDetials` envelope. The product sits at `data.product`.
class ProductDetailsModel {
  bool? status;
  String? message;
  ProductDetailsData? data;

  ProductDetailsModel({this.status, this.message, this.data});

  ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = jsonMap(json['data']);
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
    final rawProduct = jsonMap(json['product']);
    product = rawProduct == null ? null : Product.fromJson(rawProduct);
    relatedProducts = jsonList(
      json['relatedProducts'],
      RelatedProduct.fromJson,
    );
    similarProducts = jsonList(
      json['similarProducts'],
      RelatedProduct.fromJson,
    );
    sponsoredProducts = jsonList(
      json['sponsoredProducts'],
      RelatedProduct.fromJson,
    );
    banners = jsonList(json['banners'], ProductBanner.fromJson);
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
    id = jsonInt(json['id']);
    image = jsonString(json['image']);
    title = jsonString(json['title']);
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
  double? finalPrice;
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
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    desc = jsonString(json['desc']);
    description = jsonString(json['description']);
    discount = jsonInt(json['discount']);
    finalPrice = jsonDouble(json['final_price']);
    isNegotiable = jsonBool(json['is_negotiable']);
    isUrgent = jsonBool(json['is_urgent']);
    status = jsonInt(json['status']);
    price = jsonString(json['price']);
    oldPrice = json['old_price'];
    currency = jsonString(json['currency']);
    listingType = jsonString(json['listing_type']);
    listingTypeLabel = jsonString(json['listing_type_label']);
    furnishing = json['furnishing'];
    furnishingLabel = json['furnishing_label'];
    final rawSeller = jsonMap(json['seller']);
    seller = rawSeller == null ? null : Seller.fromJson(rawSeller);
    image = jsonString(json['image']);
    location = json['location'];
    cityId = json['city_id'];
    categoryId = jsonInt(json['category_id']);
    categoryType = jsonString(json['category_type']);
    subCategoryId = jsonInt(json['sub_category_id']);
    subCategory = jsonString(json['sub_category']);
    date = jsonString(json['date']);
    images = jsonList(json['images'], ProductImageItem.fromJson);
    rate = jsonString(json['rate']);
    // The backend spells these keys "commenets" / "countCommenets".
    commentsCount = jsonInt(json['countCommenets']);
    comments = json['commenets'] is List ? json['commenets'] : [];
    reviews = json['reviews'] is List ? json['reviews'] : [];
    reviewsCount = jsonInt(json['reviews_count']);
    isFavourite = jsonBool(json['isFavourite']);
    model = jsonString(json['model']);
    marka = jsonString(json['marka']);
    type = jsonString(json['type']);
    createdAt = jsonString(json['created_at']);
    views = jsonInt(json['views']);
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
  double? finalPrice;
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

  /// Only needed to prefill the edit form of the seller's own ad.
  dynamic centerId;
  String? shippingType;
  String? condition;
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

  /// Public link to the ad, e.g. https://by3li.com/ad/158 (used for sharing).
  String? deeplink;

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
    this.centerId,
    this.shippingType,
    this.condition,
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
    this.deeplink,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    desc = jsonString(json['desc']);
    description = jsonString(json['description']);
    discount = jsonInt(json['discount']);
    finalPrice = jsonDouble(json['final_price']);
    isNegotiable = jsonBool(json['is_negotiable']);
    isUrgent = jsonBool(json['is_urgent']);
    status = jsonInt(json['status']);
    price = jsonString(json['price']);
    oldPrice = json['old_price'];
    currency = jsonString(json['currency']);
    listingType = jsonString(json['listing_type']);
    listingTypeLabel = jsonString(json['listing_type_label']);
    furnishing = json['furnishing'];
    furnishingLabel = json['furnishing_label'];
    final rawSeller = jsonMap(json['seller']);
    seller = rawSeller == null ? null : Seller.fromJson(rawSeller);
    image = jsonString(json['image']);
    location = json['location'];
    cityId = json['city_id'];
    centerId = json['center_id'];
    shippingType = jsonString(json['shipping_type']);
    condition = jsonString(json['condition']);
    categoryId = jsonInt(json['category_id']);
    categoryType = jsonString(json['category_type']);
    subCategoryId = jsonInt(json['sub_category_id']);
    subCategory = jsonString(json['sub_category']);
    date = jsonString(json['date']);
    images = jsonList(json['images'], ProductImageItem.fromJson);
    rate = jsonInt(json['rate']);
    // The backend spells these keys "commenets" / "countCommenets".
    commentsCount = jsonInt(json['countCommenets']);
    comments = jsonList(json['commenets'], ProductReview.fromJson);
    reviews = jsonList(json['reviews'], ProductReview.fromJson);
    reviewsCount = jsonInt(json['reviews_count']);
    isFavourite = jsonBool(json['isFavourite']);
    isPaused = jsonBool(json['is_paused']);
    model = jsonString(json['model']);
    marka = jsonString(json['marka']);
    type = jsonString(json['type']);
    createdAt = jsonString(json['created_at']);
    views = jsonInt(json['views']);
    specifications = json['specifications'] is List
        ? List<dynamic>.from(json['specifications'])
        : [];
    final rawMap = jsonMap(json['map']);
    map = rawMap == null ? null : ProductMap.fromJson(rawMap);
    final rawTips = json['safety_tips'];
    safetyTips = rawTips is List
        ? rawTips.map((tip) => tip.toString()).toList()
        : null;
    deeplink = jsonString(json['deeplink']);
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
    jsonData['center_id'] = centerId;
    jsonData['shipping_type'] = shippingType;
    jsonData['condition'] = condition;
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
    jsonData['deeplink'] = deeplink;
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
    id = jsonInt(json['id']);
    rate = jsonInt(json['rate']);
    comment = jsonString(json['commenet']);
    user = jsonString(json['user']);
    userId = jsonInt(json['user_id']);
    userImage = jsonString(json['user_image']);
    createdAt = jsonString(json['created_at']);
    timeAgo = jsonString(json['time_ago']);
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
    id = jsonInt(json['id']);
    image = jsonString(json['image']);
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
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    image = jsonString(json['image']);
    phone = jsonString(json['phone']);
    rating = jsonInt(json['rating']);
    reviewsCount = jsonInt(json['reviews_count']);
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
