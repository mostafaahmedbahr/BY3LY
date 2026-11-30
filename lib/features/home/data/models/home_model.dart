// Home endpoint payloads are not perfectly typed on the server: ints arrive as
// strings, booleans as 0/1, image lists mix URLs with objects, and a single
// junk entry must never take the whole home screen down. Every parser below
// goes through these helpers for that reason.

String? _asString(dynamic v) => v?.toString();

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  if (v is bool) return v ? 1 : 0;
  return null;
}

bool? _asBool(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final lower = v.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return null;
}

Map<String, dynamic>? _asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : null;

/// Maps a raw list into model objects, skipping junk entries silently.
List<T>? _parseList<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw == null) return null;
  if (raw is! List) return <T>[];
  final out = <T>[];
  for (final e in raw) {
    final map = _asMap(e);
    if (map != null) out.add(fromJson(map));
  }
  return out;
}

/// Product images can be plain URL strings as well as `{id, image}` objects.
List<T>? _parseImages<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) fromMap,
  T Function(String) fromUrl,
) {
  if (raw == null) return null;
  if (raw is! List) return <T>[];
  final out = <T>[];
  for (final e in raw) {
    final map = _asMap(e);
    if (map != null) {
      out.add(fromMap(map));
    } else if (e is String && e.trim().isNotEmpty) {
      out.add(fromUrl(e.trim()));
    }
  }
  return out;
}

class HomeModel {
  bool? status;
  String? message;
  HomeDataModel? data;

  HomeModel({this.status, this.message, this.data});

  HomeModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json["status"]);
    message = _asString(json["message"]);
    final rawData = _asMap(json["data"]);
    data = rawData == null ? null : HomeDataModel.fromJson(rawData);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["status"] = status;
    jsonData["message"] = message;
    if (data != null) {
      jsonData["data"] = data?.toJson();
    }
    return jsonData;
  }
}

class HomeDataModel {
  List<Categories>? categories;
  List<BestView>? bestView;
  List<Latest>? latest;
  List<Ads>? ads;

  HomeDataModel({this.categories, this.bestView, this.latest, this.ads});

  HomeDataModel.fromJson(Map<String, dynamic> json) {
    categories = _parseList(json["categories"], Categories.fromJson);
    bestView =
        _parseList(json["bestView"], BestView.fromJson)
        // Some backends use snake_case for the same section.
        ??
        _parseList(json["best_view"], BestView.fromJson);
    latest =
        _parseList(json["latest"], Latest.fromJson) ??
        _parseList(json["new_arrivals"], Latest.fromJson);
    ads = _parseList(json["ads"], Ads.fromJson);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (categories != null) {
      jsonData["categories"] = categories?.map((e) => e.toJson()).toList();
    }
    if (bestView != null) {
      jsonData["bestView"] = bestView?.map((e) => e.toJson()).toList();
    }
    if (latest != null) {
      jsonData["latest"] = latest?.map((e) => e.toJson()).toList();
    }
    if (ads != null) {
      jsonData["ads"] = ads?.map((e) => e.toJson()).toList();
    }
    return jsonData;
  }
}

class Ads {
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
  Seller2? seller;
  String? image;
  String? location;
  int? cityId;
  int? centerId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<Images2>? images;
  String? rate;
  int? countCommenets;
  List<dynamic>? commenets;
  List<dynamic>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  String? createdAt;

  Ads({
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
    this.countCommenets,
    this.commenets,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
  });

  Ads.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    desc = _asString(json["desc"]);
    description = _asString(json["description"]);
    discount = _asInt(json["discount"]);
    finalPrice = _asInt(json["final_price"]);
    isNegotiable = _asBool(json["is_negotiable"]);
    isUrgent = _asBool(json["is_urgent"]);
    isPaused = _asBool(json["is_paused"]);
    status = _asInt(json["status"]);
    paymentMethod = json["payment_method"];
    paymentStatus = json["payment_status"];
    publicationFee = json["publication_fee"];
    transferReference = json["transfer_reference"];
    receiptUrl = json["receipt_url"];
    price = _asString(json["price"]);
    oldPrice = json["old_price"];
    currency = _asString(json["currency"]);
    shippingType = _asString(json["shipping_type"]);
    shippingTypeLabel = _asString(json["shipping_type_label"]);
    condition = _asString(json["condition"]);
    conditionLabel = _asString(json["condition_label"]);
    listingType = _asString(json["listing_type"]);
    listingTypeLabel = _asString(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final sellerJson = _asMap(json["seller"]);
    seller = sellerJson == null ? null : Seller2.fromJson(sellerJson);
    image = _asString(json["image"]);
    location = _asString(json["location"]);
    cityId = _asInt(json["city_id"]);
    centerId = _asInt(json["center_id"]);
    categoryId = _asInt(json["category_id"]);
    categoryType = _asString(json["category_type"]);
    subCategoryId = _asInt(json["sub_category_id"]);
    subCategory = _asString(json["sub_category"]);
    date = _asString(json["date"]);
    images = _parseImages(
      json["images"],
      Images2.fromJson,
      (url) => Images2(image: url),
    );
    rate = _asString(json["rate"]);
    countCommenets = _asInt(json["countCommenets"]);
    commenets = json["commenets"] is List ? json["commenets"] as List : null;
    reviews = json["reviews"] is List ? json["reviews"] as List : null;
    reviewsCount = _asInt(json["reviews_count"]);
    isFavourite = _asBool(json["isFavourite"]);
    model = _asString(json["model"]);
    marka = _asString(json["marka"]);
    type = _asString(json["type"]);
    createdAt = _asString(json["created_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["desc"] = desc;
    jsonData["description"] = description;
    jsonData["discount"] = discount;
    jsonData["final_price"] = finalPrice;
    jsonData["is_negotiable"] = isNegotiable;
    jsonData["is_urgent"] = isUrgent;
    jsonData["is_paused"] = isPaused;
    jsonData["status"] = status;
    jsonData["payment_method"] = paymentMethod;
    jsonData["payment_status"] = paymentStatus;
    jsonData["publication_fee"] = publicationFee;
    jsonData["transfer_reference"] = transferReference;
    jsonData["receipt_url"] = receiptUrl;
    jsonData["price"] = price;
    jsonData["old_price"] = oldPrice;
    jsonData["currency"] = currency;
    jsonData["shipping_type"] = shippingType;
    jsonData["shipping_type_label"] = shippingTypeLabel;
    jsonData["condition"] = condition;
    jsonData["condition_label"] = conditionLabel;
    jsonData["listing_type"] = listingType;
    jsonData["listing_type_label"] = listingTypeLabel;
    jsonData["furnishing"] = furnishing;
    jsonData["furnishing_label"] = furnishingLabel;
    if (seller != null) {
      jsonData["seller"] = seller?.toJson();
    }
    jsonData["image"] = image;
    jsonData["location"] = location;
    jsonData["city_id"] = cityId;
    jsonData["center_id"] = centerId;
    jsonData["category_id"] = categoryId;
    jsonData["category_type"] = categoryType;
    jsonData["sub_category_id"] = subCategoryId;
    jsonData["sub_category"] = subCategory;
    jsonData["date"] = date;
    if (images != null) {
      jsonData["images"] = images?.map((e) => e.toJson()).toList();
    }
    jsonData["rate"] = rate;
    jsonData["countCommenets"] = countCommenets;
    if (commenets != null) {
      jsonData["commenets"] = commenets;
    }
    if (reviews != null) {
      jsonData["reviews"] = reviews;
    }
    jsonData["reviews_count"] = reviewsCount;
    jsonData["isFavourite"] = isFavourite;
    jsonData["model"] = model;
    jsonData["marka"] = marka;
    jsonData["type"] = type;
    jsonData["created_at"] = createdAt;
    return jsonData;
  }
}

class Images2 {
  int? id;
  String? image;

  Images2({this.id, this.image});

  Images2.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    image = _asString(json["image"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["image"] = image;
    return jsonData;
  }
}

class Seller2 {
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

  Seller2({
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

  Seller2.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    image = _asString(json["image"]);
    phone = _asString(json["phone"]);
    contactMethod = _asString(json["contact_method"]);
    canChat = _asBool(json["can_chat"]);
    canCall = _asBool(json["can_call"]);
    storeName = _asString(json["store_name"]);
    rating = _asInt(json["rating"]);
    reviewsCount = _asInt(json["reviews_count"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["image"] = image;
    jsonData["phone"] = phone;
    jsonData["contact_method"] = contactMethod;
    jsonData["can_chat"] = canChat;
    jsonData["can_call"] = canCall;
    jsonData["store_name"] = storeName;
    jsonData["rating"] = rating;
    jsonData["reviews_count"] = reviewsCount;
    return jsonData;
  }
}

class Latest {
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
  dynamic shippingType;
  dynamic shippingTypeLabel;
  String? condition;
  String? conditionLabel;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  Seller1? seller;
  String? image;
  String? location;
  int? cityId;
  int? centerId;
  int? categoryId;
  String? categoryType;
  dynamic subCategoryId;
  dynamic subCategory;
  String? date;
  List<Images1>? images;
  String? rate;
  int? countCommenets;
  List<dynamic>? commenets;
  List<dynamic>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  String? createdAt;

  Latest({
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
    this.countCommenets,
    this.commenets,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
  });

  Latest.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    desc = _asString(json["desc"]);
    description = _asString(json["description"]);
    discount = _asInt(json["discount"]);
    finalPrice = _asInt(json["final_price"]);
    isNegotiable = _asBool(json["is_negotiable"]);
    isUrgent = _asBool(json["is_urgent"]);
    isPaused = _asBool(json["is_paused"]);
    status = _asInt(json["status"]);
    paymentMethod = json["payment_method"];
    paymentStatus = json["payment_status"];
    publicationFee = json["publication_fee"];
    transferReference = json["transfer_reference"];
    receiptUrl = json["receipt_url"];
    price = _asString(json["price"]);
    oldPrice = json["old_price"];
    currency = _asString(json["currency"]);
    shippingType = json["shipping_type"];
    shippingTypeLabel = json["shipping_type_label"];
    condition = _asString(json["condition"]);
    conditionLabel = _asString(json["condition_label"]);
    listingType = _asString(json["listing_type"]);
    listingTypeLabel = _asString(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final sellerJson = _asMap(json["seller"]);
    seller = sellerJson == null ? null : Seller1.fromJson(sellerJson);
    image = _asString(json["image"]);
    location = _asString(json["location"]);
    cityId = _asInt(json["city_id"]);
    centerId = _asInt(json["center_id"]);
    categoryId = _asInt(json["category_id"]);
    categoryType = _asString(json["category_type"]);
    subCategoryId = json["sub_category_id"];
    subCategory = json["sub_category"];
    date = _asString(json["date"]);
    images = _parseImages(
      json["images"],
      Images1.fromJson,
      (url) => Images1(image: url),
    );
    rate = _asString(json["rate"]);
    countCommenets = _asInt(json["countCommenets"]);
    commenets = json["commenets"] is List ? json["commenets"] as List : null;
    reviews = json["reviews"] is List ? json["reviews"] as List : null;
    reviewsCount = _asInt(json["reviews_count"]);
    isFavourite = _asBool(json["isFavourite"]);
    model = _asString(json["model"]);
    marka = _asString(json["marka"]);
    type = _asString(json["type"]);
    createdAt = _asString(json["created_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["desc"] = desc;
    jsonData["description"] = description;
    jsonData["discount"] = discount;
    jsonData["final_price"] = finalPrice;
    jsonData["is_negotiable"] = isNegotiable;
    jsonData["is_urgent"] = isUrgent;
    jsonData["is_paused"] = isPaused;
    jsonData["status"] = status;
    jsonData["payment_method"] = paymentMethod;
    jsonData["payment_status"] = paymentStatus;
    jsonData["publication_fee"] = publicationFee;
    jsonData["transfer_reference"] = transferReference;
    jsonData["receipt_url"] = receiptUrl;
    jsonData["price"] = price;
    jsonData["old_price"] = oldPrice;
    jsonData["currency"] = currency;
    jsonData["shipping_type"] = shippingType;
    jsonData["shipping_type_label"] = shippingTypeLabel;
    jsonData["condition"] = condition;
    jsonData["condition_label"] = conditionLabel;
    jsonData["listing_type"] = listingType;
    jsonData["listing_type_label"] = listingTypeLabel;
    jsonData["furnishing"] = furnishing;
    jsonData["furnishing_label"] = furnishingLabel;
    if (seller != null) {
      jsonData["seller"] = seller?.toJson();
    }
    jsonData["image"] = image;
    jsonData["location"] = location;
    jsonData["city_id"] = cityId;
    jsonData["center_id"] = centerId;
    jsonData["category_id"] = categoryId;
    jsonData["category_type"] = categoryType;
    jsonData["sub_category_id"] = subCategoryId;
    jsonData["sub_category"] = subCategory;
    jsonData["date"] = date;
    if (images != null) {
      jsonData["images"] = images?.map((e) => e.toJson()).toList();
    }
    jsonData["rate"] = rate;
    jsonData["countCommenets"] = countCommenets;
    if (commenets != null) {
      jsonData["commenets"] = commenets;
    }
    if (reviews != null) {
      jsonData["reviews"] = reviews;
    }
    jsonData["reviews_count"] = reviewsCount;
    jsonData["isFavourite"] = isFavourite;
    jsonData["model"] = model;
    jsonData["marka"] = marka;
    jsonData["type"] = type;
    jsonData["created_at"] = createdAt;
    return jsonData;
  }
}

class Images1 {
  int? id;
  String? image;

  Images1({this.id, this.image});

  Images1.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    image = _asString(json["image"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["image"] = image;
    return jsonData;
  }
}

class Seller1 {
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

  Seller1({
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

  Seller1.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    image = _asString(json["image"]);
    phone = _asString(json["phone"]);
    contactMethod = _asString(json["contact_method"]);
    canChat = _asBool(json["can_chat"]);
    canCall = _asBool(json["can_call"]);
    storeName = _asString(json["store_name"]);
    rating = _asInt(json["rating"]);
    reviewsCount = _asInt(json["reviews_count"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["image"] = image;
    jsonData["phone"] = phone;
    jsonData["contact_method"] = contactMethod;
    jsonData["can_chat"] = canChat;
    jsonData["can_call"] = canCall;
    jsonData["store_name"] = storeName;
    jsonData["rating"] = rating;
    jsonData["reviews_count"] = reviewsCount;
    return jsonData;
  }
}

class BestView {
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
  Seller? seller;
  String? image;
  String? location;
  int? cityId;
  int? centerId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<Images>? images;
  int? rate;
  int? countCommenets;
  List<Commenets>? commenets;
  List<Reviews>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  String? createdAt;

  BestView({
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
    this.countCommenets,
    this.commenets,
    this.reviews,
    this.reviewsCount,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.createdAt,
  });

  BestView.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    desc = _asString(json["desc"]);
    description = _asString(json["description"]);
    discount = _asInt(json["discount"]);
    finalPrice = _asInt(json["final_price"]);
    isNegotiable = _asBool(json["is_negotiable"]);
    isUrgent = _asBool(json["is_urgent"]);
    isPaused = _asBool(json["is_paused"]);
    status = _asInt(json["status"]);
    paymentMethod = json["payment_method"];
    paymentStatus = json["payment_status"];
    publicationFee = json["publication_fee"];
    transferReference = json["transfer_reference"];
    receiptUrl = json["receipt_url"];
    price = _asString(json["price"]);
    oldPrice = json["old_price"];
    currency = _asString(json["currency"]);
    shippingType = _asString(json["shipping_type"]);
    shippingTypeLabel = _asString(json["shipping_type_label"]);
    condition = _asString(json["condition"]);
    conditionLabel = _asString(json["condition_label"]);
    listingType = _asString(json["listing_type"]);
    listingTypeLabel = _asString(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final sellerJson = _asMap(json["seller"]);
    seller = sellerJson == null ? null : Seller.fromJson(sellerJson);
    image = _asString(json["image"]);
    location = _asString(json["location"]);
    cityId = _asInt(json["city_id"]);
    centerId = _asInt(json["center_id"]);
    categoryId = _asInt(json["category_id"]);
    categoryType = _asString(json["category_type"]);
    subCategoryId = _asInt(json["sub_category_id"]);
    subCategory = _asString(json["sub_category"]);
    date = _asString(json["date"]);
    images = _parseImages(
      json["images"],
      Images.fromJson,
      (url) => Images(image: url),
    );
    rate = _asInt(json["rate"]);
    countCommenets = _asInt(json["countCommenets"]);
    commenets = _parseList(json["commenets"], Commenets.fromJson);
    reviews = _parseList(json["reviews"], Reviews.fromJson);
    reviewsCount = _asInt(json["reviews_count"]);
    isFavourite = _asBool(json["isFavourite"]);
    model = _asString(json["model"]);
    marka = _asString(json["marka"]);
    type = _asString(json["type"]);
    createdAt = _asString(json["created_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["desc"] = desc;
    jsonData["description"] = description;
    jsonData["discount"] = discount;
    jsonData["final_price"] = finalPrice;
    jsonData["is_negotiable"] = isNegotiable;
    jsonData["is_urgent"] = isUrgent;
    jsonData["is_paused"] = isPaused;
    jsonData["status"] = status;
    jsonData["payment_method"] = paymentMethod;
    jsonData["payment_status"] = paymentStatus;
    jsonData["publication_fee"] = publicationFee;
    jsonData["transfer_reference"] = transferReference;
    jsonData["receipt_url"] = receiptUrl;
    jsonData["price"] = price;
    jsonData["old_price"] = oldPrice;
    jsonData["currency"] = currency;
    jsonData["shipping_type"] = shippingType;
    jsonData["shipping_type_label"] = shippingTypeLabel;
    jsonData["condition"] = condition;
    jsonData["condition_label"] = conditionLabel;
    jsonData["listing_type"] = listingType;
    jsonData["listing_type_label"] = listingTypeLabel;
    jsonData["furnishing"] = furnishing;
    jsonData["furnishing_label"] = furnishingLabel;
    if (seller != null) {
      jsonData["seller"] = seller?.toJson();
    }
    jsonData["image"] = image;
    jsonData["location"] = location;
    jsonData["city_id"] = cityId;
    jsonData["center_id"] = centerId;
    jsonData["category_id"] = categoryId;
    jsonData["category_type"] = categoryType;
    jsonData["sub_category_id"] = subCategoryId;
    jsonData["sub_category"] = subCategory;
    jsonData["date"] = date;
    if (images != null) {
      jsonData["images"] = images?.map((e) => e.toJson()).toList();
    }
    jsonData["rate"] = rate;
    jsonData["countCommenets"] = countCommenets;
    if (commenets != null) {
      jsonData["commenets"] = commenets?.map((e) => e.toJson()).toList();
    }
    if (reviews != null) {
      jsonData["reviews"] = reviews?.map((e) => e.toJson()).toList();
    }
    jsonData["reviews_count"] = reviewsCount;
    jsonData["isFavourite"] = isFavourite;
    jsonData["model"] = model;
    jsonData["marka"] = marka;
    jsonData["type"] = type;
    jsonData["created_at"] = createdAt;
    return jsonData;
  }
}

class Reviews {
  int? id;
  int? rate;
  dynamic commenet;
  String? user;
  int? userId;
  String? userImage;
  String? createdAt;
  String? timeAgo;

  Reviews({
    this.id,
    this.rate,
    this.commenet,
    this.user,
    this.userId,
    this.userImage,
    this.createdAt,
    this.timeAgo,
  });

  Reviews.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    rate = _asInt(json["rate"]);
    commenet = json["commenet"];
    user = _asString(json["user"]);
    userId = _asInt(json["user_id"]);
    userImage = _asString(json["user_image"]);
    createdAt = _asString(json["created_at"]);
    timeAgo = _asString(json["time_ago"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["rate"] = rate;
    jsonData["commenet"] = commenet;
    jsonData["user"] = user;
    jsonData["user_id"] = userId;
    jsonData["user_image"] = userImage;
    jsonData["created_at"] = createdAt;
    jsonData["time_ago"] = timeAgo;
    return jsonData;
  }
}

class Commenets {
  int? id;
  int? rate;
  dynamic commenet;
  String? user;
  int? userId;
  String? userImage;
  String? createdAt;
  String? timeAgo;

  Commenets({
    this.id,
    this.rate,
    this.commenet,
    this.user,
    this.userId,
    this.userImage,
    this.createdAt,
    this.timeAgo,
  });

  Commenets.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    rate = _asInt(json["rate"]);
    commenet = json["commenet"];
    user = _asString(json["user"]);
    userId = _asInt(json["user_id"]);
    userImage = _asString(json["user_image"]);
    createdAt = _asString(json["created_at"]);
    timeAgo = _asString(json["time_ago"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["rate"] = rate;
    jsonData["commenet"] = commenet;
    jsonData["user"] = user;
    jsonData["user_id"] = userId;
    jsonData["user_image"] = userImage;
    jsonData["created_at"] = createdAt;
    jsonData["time_ago"] = timeAgo;
    return jsonData;
  }
}

class Images {
  int? id;
  String? image;

  Images({this.id, this.image});

  Images.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    image = _asString(json["image"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["image"] = image;
    return jsonData;
  }
}

class Seller {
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

  Seller({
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

  Seller.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    image = _asString(json["image"]);
    phone = _asString(json["phone"]);
    contactMethod = _asString(json["contact_method"]);
    canChat = _asBool(json["can_chat"]);
    canCall = _asBool(json["can_call"]);
    storeName = _asString(json["store_name"]);
    rating = _asInt(json["rating"]);
    reviewsCount = _asInt(json["reviews_count"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["image"] = image;
    jsonData["phone"] = phone;
    jsonData["contact_method"] = contactMethod;
    jsonData["can_chat"] = canChat;
    jsonData["can_call"] = canCall;
    jsonData["store_name"] = storeName;
    jsonData["rating"] = rating;
    jsonData["reviews_count"] = reviewsCount;
    return jsonData;
  }
}

class Categories {
  int? id;
  String? name;
  String? image;
  int? isAvailable;

  Categories({this.id, this.name, this.image, this.isAvailable});

  Categories.fromJson(Map<String, dynamic> json) {
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    image = _asString(json["image"]);
    isAvailable = _asInt(json["is_available"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["image"] = image;
    jsonData["is_available"] = isAvailable;
    return jsonData;
  }
}
