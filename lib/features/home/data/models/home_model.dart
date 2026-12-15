import 'lenient_json.dart';

typedef _J = LenientJson;

class HomeModel {
  bool? status;
  String? message;
  HomeDataModel? data;

  HomeModel({this.status, this.message, this.data});

  HomeModel.fromJson(Map<String, dynamic> json) {
    status = _J.boolean(json["status"]);
    message = _J.string(json["message"]);
    final rawData = _J.map(json["data"]);
    data = rawData == null ? null : HomeDataModel.fromJson(rawData);
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    if (data != null) "data": data!.toJson(),
  };
}

class HomeDataModel {
  List<HomeCategory>? categories;
  List<HomeProduct>? bestView;
  List<HomeProduct>? latest;
  List<HomeProduct>? ads;

  HomeDataModel({this.categories, this.bestView, this.latest, this.ads});

  HomeDataModel.fromJson(Map<String, dynamic> json) {
    categories = _J.list(json["categories"], HomeCategory.fromJson);
    // Some backends use other keys for the same sections.
    bestView =
        _J.list(json["bestView"], HomeProduct.fromJson) ??
        _J.list(json["best_view"], HomeProduct.fromJson);
    latest =
        _J.list(json["latest"], HomeProduct.fromJson) ??
        _J.list(json["new_arrivals"], HomeProduct.fromJson);
    ads = _J.list(json["ads"], HomeProduct.fromJson);
  }

  Map<String, dynamic> toJson() => {
    if (categories != null)
      "categories": categories!.map((e) => e.toJson()).toList(),
    if (bestView != null) "bestView": bestView!.map((e) => e.toJson()).toList(),
    if (latest != null) "latest": latest!.map((e) => e.toJson()).toList(),
    if (ads != null) "ads": ads!.map((e) => e.toJson()).toList(),
  };
}

/// A product card as returned by every home section (best-view, latest, ads).
class HomeProduct {
  int? id;
  String? name;
  String? desc;
  String? description;
  int? discount;
  int? finalPrice;
  bool? isNegotiable;
  bool? isUrgent;
  bool? isPaused;
  int? status;
  dynamic paymentMethod;
  dynamic paymentStatus;
  dynamic publicationFee;
  dynamic transferReference;
  dynamic receiptUrl;
  String? price;
  dynamic oldPrice;
  String? currency;
  String? shippingType;
  String? shippingTypeLabel;
  String? condition;
  String? conditionLabel;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  ProductSeller? seller;
  String? image;
  String? location;
  int? cityId;
  int? centerId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<ProductImage>? images;
  String? rate;
  int? commentsCount;
  List<ProductReview>? comments;
  List<ProductReview>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  String? createdAt;

  HomeProduct({
    this.id,
    this.name,
    this.desc,
    this.description,
    this.discount,
    this.finalPrice,
    this.isNegotiable,
    this.isUrgent,
    this.isPaused,
    this.status,
    this.paymentMethod,
    this.paymentStatus,
    this.publicationFee,
    this.transferReference,
    this.receiptUrl,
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
    this.commentsCount,
    this.comments,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
  });

  HomeProduct.fromJson(Map<String, dynamic> json) {
    id = _J.integer(json["id"]);
    name = _J.string(json["name"]);
    desc = _J.string(json["desc"]);
    description = _J.string(json["description"]);
    discount = _J.integer(json["discount"]);
    finalPrice = _J.integer(json["final_price"]);
    isNegotiable = _J.boolean(json["is_negotiable"]);
    isUrgent = _J.boolean(json["is_urgent"]);
    isPaused = _J.boolean(json["is_paused"]);
    status = _J.integer(json["status"]);
    paymentMethod = json["payment_method"];
    paymentStatus = json["payment_status"];
    publicationFee = json["publication_fee"];
    transferReference = json["transfer_reference"];
    receiptUrl = json["receipt_url"];
    price = _J.string(json["price"]);
    oldPrice = json["old_price"];
    currency = _J.string(json["currency"]);
    shippingType = _J.string(json["shipping_type"]);
    shippingTypeLabel = _J.string(json["shipping_type_label"]);
    condition = _J.string(json["condition"]);
    conditionLabel = _J.string(json["condition_label"]);
    listingType = _J.string(json["listing_type"]);
    listingTypeLabel = _J.string(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final sellerJson = _J.map(json["seller"]);
    seller = sellerJson == null ? null : ProductSeller.fromJson(sellerJson);
    image = _J.string(json["image"]);
    location = _J.string(json["location"]);
    cityId = _J.integer(json["city_id"]);
    centerId = _J.integer(json["center_id"]);
    categoryId = _J.integer(json["category_id"]);
    categoryType = _J.string(json["category_type"]);
    subCategoryId = _J.integer(json["sub_category_id"]);
    subCategory = _J.string(json["sub_category"]);
    date = _J.string(json["date"]);
    images = _J.listOrStrings(
      json["images"],
      ProductImage.fromJson,
      (url) => ProductImage(image: url),
    );
    rate = _J.string(json["rate"]);
    commentsCount = _J.integer(json["countCommenets"]);
    comments = _J.list(json["commenets"], ProductReview.fromJson);
    reviews = _J.list(json["reviews"], ProductReview.fromJson);
    reviewsCount = _J.integer(json["reviews_count"]);
    isFavourite = _J.boolean(json["isFavourite"]);
    model = _J.string(json["model"]);
    marka = _J.string(json["marka"]);
    type = _J.string(json["type"]);
    createdAt = _J.string(json["created_at"]);
  }

  /// Usable image URLs: the `images[]` gallery first, then the single `image`
  /// field. A product may have neither — the card then shows its fallback.
  List<String> get galleryUrls {
    final urls = <String>[
      for (final img in images ?? const <ProductImage>[])
        if (img.image?.trim() case final url? when url.isNotEmpty) url,
    ];
    final single = image?.trim() ?? '';
    if (urls.isEmpty && single.isNotEmpty) urls.add(single);
    return urls;
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "desc": desc,
    "description": description,
    "discount": discount,
    "final_price": finalPrice,
    "is_negotiable": isNegotiable,
    "is_urgent": isUrgent,
    "is_paused": isPaused,
    "status": status,
    "payment_method": paymentMethod,
    "payment_status": paymentStatus,
    "publication_fee": publicationFee,
    "transfer_reference": transferReference,
    "receipt_url": receiptUrl,
    "price": price,
    "old_price": oldPrice,
    "currency": currency,
    "shipping_type": shippingType,
    "shipping_type_label": shippingTypeLabel,
    "condition": condition,
    "condition_label": conditionLabel,
    "listing_type": listingType,
    "listing_type_label": listingTypeLabel,
    "furnishing": furnishing,
    "furnishing_label": furnishingLabel,
    if (seller != null) "seller": seller!.toJson(),
    "image": image,
    "location": location,
    "city_id": cityId,
    "center_id": centerId,
    "category_id": categoryId,
    "category_type": categoryType,
    "sub_category_id": subCategoryId,
    "sub_category": subCategory,
    "date": date,
    if (images != null) "images": images!.map((e) => e.toJson()).toList(),
    "rate": rate,
    "countCommenets": commentsCount,
    if (comments != null)
      "commenets": comments!.map((e) => e.toJson()).toList(),
    if (reviews != null) "reviews": reviews!.map((e) => e.toJson()).toList(),
    "reviews_count": reviewsCount,
    "isFavourite": isFavourite,
    "model": model,
    "marka": marka,
    "type": type,
    "created_at": createdAt,
  };
}

class ProductImage {
  int? id;
  String? image;

  ProductImage({this.id, this.image});

  ProductImage.fromJson(Map<String, dynamic> json) {
    id = _J.integer(json["id"]);
    image = _J.string(json["image"]);
  }

  Map<String, dynamic> toJson() => {"id": id, "image": image};
}

class ProductSeller {
  int? id;
  String? name;
  String? image;
  String? phone;
  String? contactMethod;
  bool? canChat;
  bool? canCall;
  String? storeName;
  int? rating;
  int? reviewsCount;

  ProductSeller({
    this.id,
    this.name,
    this.image,
    this.phone,
    this.contactMethod,
    this.canChat,
    this.canCall,
    this.storeName,
    this.rating,
    this.reviewsCount,
  });

  ProductSeller.fromJson(Map<String, dynamic> json) {
    id = _J.integer(json["id"]);
    name = _J.string(json["name"]);
    image = _J.string(json["image"]);
    phone = _J.string(json["phone"]);
    contactMethod = _J.string(json["contact_method"]);
    canChat = _J.boolean(json["can_chat"]);
    canCall = _J.boolean(json["can_call"]);
    storeName = _J.string(json["store_name"]);
    rating = _J.integer(json["rating"]);
    reviewsCount = _J.integer(json["reviews_count"]);
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "image": image,
    "phone": phone,
    "contact_method": contactMethod,
    "can_chat": canChat,
    "can_call": canCall,
    "store_name": storeName,
    "rating": rating,
    "reviews_count": reviewsCount,
  };
}

/// A rating or comment left on a product (same shape for both lists).
class ProductReview {
  int? id;
  int? rate;
  dynamic comment;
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
    id = _J.integer(json["id"]);
    rate = _J.integer(json["rate"]);
    comment = json["commenet"];
    user = _J.string(json["user"]);
    userId = _J.integer(json["user_id"]);
    userImage = _J.string(json["user_image"]);
    createdAt = _J.string(json["created_at"]);
    timeAgo = _J.string(json["time_ago"]);
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "rate": rate,
    "commenet": comment,
    "user": user,
    "user_id": userId,
    "user_image": userImage,
    "created_at": createdAt,
    "time_ago": timeAgo,
  };
}

class HomeCategory {
  int? id;
  String? name;
  String? image;
  int? isAvailable;

  HomeCategory({this.id, this.name, this.image, this.isAvailable});

  HomeCategory.fromJson(Map<String, dynamic> json) {
    id = _J.integer(json["id"]);
    name = _J.string(json["name"]);
    image = _J.string(json["image"]);
    isAvailable = _J.integer(json["is_available"]);
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "image": image,
    "is_available": isAvailable,
  };
}
