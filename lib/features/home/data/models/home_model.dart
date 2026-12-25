import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/features/wanted/data/models/wanted_model.dart';

class HomeModel {
  bool? status;
  String? message;
  HomeDataModel? data;

  HomeModel({this.status, this.message, this.data});

  HomeModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final rawData = jsonMap(json["data"]);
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

  /// Latest visible "ناقصني" requests (not ads).
  List<WantedModel>? wanted;

  HomeDataModel({
    this.categories,
    this.bestView,
    this.latest,
    this.ads,
    this.wanted,
  });

  HomeDataModel.fromJson(Map<String, dynamic> json) {
    categories = jsonList(json["categories"], HomeCategory.fromJson);
    // Some backends use other keys for the same sections.
    bestView =
        jsonList(json["bestView"], HomeProduct.fromJson) ??
        jsonList(json["best_view"], HomeProduct.fromJson);
    latest =
        jsonList(json["latest"], HomeProduct.fromJson) ??
        jsonList(json["new_arrivals"], HomeProduct.fromJson);
    ads = jsonList(json["ads"], HomeProduct.fromJson);
    wanted = jsonList(json["wanted"], WantedModel.fromJson);
  }

  Map<String, dynamic> toJson() => {
    if (categories != null)
      "categories": categories!.map((e) => e.toJson()).toList(),
    if (bestView != null) "bestView": bestView!.map((e) => e.toJson()).toList(),
    if (latest != null) "latest": latest!.map((e) => e.toJson()).toList(),
    if (ads != null) "ads": ads!.map((e) => e.toJson()).toList(),
    if (wanted != null) "wanted": wanted!.map((e) => e.toJson()).toList(),
  };
}

/// A product card as returned by every home section (best-view, latest, ads).
class HomeProduct {
  int? id;
  String? name;
  String? desc;
  String? description;
  int? discount;
  double? finalPrice;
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
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    desc = jsonString(json["desc"]);
    description = jsonString(json["description"]);
    discount = jsonInt(json["discount"]);
    finalPrice = jsonDouble(json["final_price"]);
    isNegotiable = jsonBool(json["is_negotiable"]);
    isUrgent = jsonBool(json["is_urgent"]);
    isPaused = jsonBool(json["is_paused"]);
    status = jsonInt(json["status"]);
    paymentMethod = json["payment_method"];
    paymentStatus = json["payment_status"];
    publicationFee = json["publication_fee"];
    transferReference = json["transfer_reference"];
    receiptUrl = json["receipt_url"];
    price = jsonString(json["price"]);
    oldPrice = json["old_price"];
    currency = jsonString(json["currency"]);
    shippingType = jsonString(json["shipping_type"]);
    shippingTypeLabel = jsonString(json["shipping_type_label"]);
    condition = jsonString(json["condition"]);
    conditionLabel = jsonString(json["condition_label"]);
    listingType = jsonString(json["listing_type"]);
    listingTypeLabel = jsonString(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final sellerJson = jsonMap(json["seller"]);
    seller = sellerJson == null ? null : ProductSeller.fromJson(sellerJson);
    image = jsonString(json["image"]);
    location = jsonString(json["location"]);
    cityId = jsonInt(json["city_id"]);
    centerId = jsonInt(json["center_id"]);
    categoryId = jsonInt(json["category_id"]);
    categoryType = jsonString(json["category_type"]);
    subCategoryId = jsonInt(json["sub_category_id"]);
    subCategory = jsonString(json["sub_category"]);
    date = jsonString(json["date"]);
    images = jsonListOrStrings(
      json["images"],
      ProductImage.fromJson,
      (url) => ProductImage(image: url),
    );
    rate = jsonString(json["rate"]);
    commentsCount = jsonInt(json["countCommenets"]);
    comments = jsonList(json["commenets"], ProductReview.fromJson);
    reviews = jsonList(json["reviews"], ProductReview.fromJson);
    reviewsCount = jsonInt(json["reviews_count"]);
    isFavourite = jsonBool(json["isFavourite"]);
    model = jsonString(json["model"]);
    marka = jsonString(json["marka"]);
    type = jsonString(json["type"]);
    createdAt = jsonString(json["created_at"]);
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
    id = jsonInt(json["id"]);
    image = jsonString(json["image"]);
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
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    image = jsonString(json["image"]);
    phone = jsonString(json["phone"]);
    contactMethod = jsonString(json["contact_method"]);
    canChat = jsonBool(json["can_chat"]);
    canCall = jsonBool(json["can_call"]);
    storeName = jsonString(json["store_name"]);
    rating = jsonInt(json["rating"]);
    reviewsCount = jsonInt(json["reviews_count"]);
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
    id = jsonInt(json["id"]);
    rate = jsonInt(json["rate"]);
    comment = json["commenet"];
    user = jsonString(json["user"]);
    userId = jsonInt(json["user_id"]);
    userImage = jsonString(json["user_image"]);
    createdAt = jsonString(json["created_at"]);
    timeAgo = jsonString(json["time_ago"]);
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
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    image = jsonString(json["image"]);
    isAvailable = jsonInt(json["is_available"]);
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "image": image,
    "is_available": isAvailable,
  };
}
