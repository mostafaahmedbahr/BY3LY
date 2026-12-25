import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/features/productsFilter/data/models/filterable_product.dart';

class AllProductsSearchModel {
  bool? status;
  String? message;
  Data? data;

  AllProductsSearchModel({this.status, this.message, this.data});

  AllProductsSearchModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    data = raw is Map ? Data.fromJson(Map<String, dynamic>.from(raw)) : null;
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

class Data {
  List<Products>? products;
  Pagination? pagination;

  Data({this.products, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    products = jsonList(json["products"], Products.fromJson);
    final rawPagination = json["pagination"];
    pagination = rawPagination is Map
        ? Pagination.fromJson(Map<String, dynamic>.from(rawPagination))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (products != null) {
      jsonData["products"] = products?.map((e) => e.toJson()).toList();
    }
    if (pagination != null) {
      jsonData["pagination"] = pagination?.toJson();
    }
    return jsonData;
  }
}

class Pagination {
  int? currentPage;
  int? lastPage;
  int? totalPages;
  int? perPage;
  int? total;

  Pagination({
    this.currentPage,
    this.lastPage,
    this.totalPages,
    this.perPage,
    this.total,
  });

  Pagination.fromJson(Map<String, dynamic> json) {
    currentPage = jsonInt(json["current_page"]);
    // Laravel uses `last_page`; this API returns `total_pages`. Support both.
    lastPage = jsonInt(json["last_page"]);
    totalPages = jsonInt(json["total_pages"]);
    perPage = jsonInt(json["per_page"]);
    total = jsonInt(json["total"]);
  }

  /// Last page number regardless of which key the backend used.
  int? get resolvedLastPage => lastPage ?? totalPages;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["current_page"] = currentPage;
    jsonData["last_page"] = lastPage;
    jsonData["total_pages"] = totalPages;
    jsonData["per_page"] = perPage;
    jsonData["total"] = total;
    return jsonData;
  }
}

class Products implements FilterableProduct {
  int? id;
  @override
  String? name;
  @override
  String? desc;
  String? description;
  int? discount;
  double? finalPrice;
  bool? isNegotiable;
  bool? isUrgent;
  int? status;
  @override
  String? price;
  dynamic oldPrice;
  String? currency;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  Seller? seller;
  String? image;
  @override
  dynamic location;
  @override
  dynamic cityId;
  @override
  dynamic centerId;
  @override
  int? categoryId;
  String? categoryType;
  @override
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<dynamic>? images;
  String? rate;
  int? countCommenets;
  List<dynamic>? commenets;
  List<dynamic>? reviews;
  int? reviewsCount;
  bool? isFavourite;
  String? model;
  String? marka;
  @override
  String? type;
  String? createdAt;
  int? views;
  @override
  String? shippingType;
  @override
  String? condition;

  Products({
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
    this.shippingType,
    this.condition,
    this.views,
  });

  Products.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    desc = jsonString(json["desc"]);
    description = jsonString(json["description"]);
    discount = jsonInt(json["discount"]);
    finalPrice = jsonDouble(json["final_price"]);
    isNegotiable = jsonBool(json["is_negotiable"]);
    isUrgent = jsonBool(json["is_urgent"]);
    status = jsonInt(json["status"]);
    price = jsonString(json["price"]);
    oldPrice = json["old_price"];
    currency = jsonString(json["currency"]);
    listingType = jsonString(json["listing_type"]);
    listingTypeLabel = jsonString(json["listing_type_label"]);
    furnishing = json["furnishing"];
    furnishingLabel = json["furnishing_label"];
    final rawSeller = json["seller"];
    seller = rawSeller is Map
        ? Seller.fromJson(Map<String, dynamic>.from(rawSeller))
        : null;
    image = jsonString(json["image"]);
    location = json["location"];
    cityId = json["city_id"];
    centerId = json["center_id"];
    categoryId = jsonInt(json["category_id"]);
    categoryType = jsonString(json["category_type"]);
    subCategoryId = jsonInt(json["sub_category_id"]);
    subCategory = jsonString(json["sub_category"]);
    date = jsonString(json["date"]);
    images = json["images"] is List ? json["images"] as List : null;
    rate = jsonString(json["rate"]);
    countCommenets = jsonInt(json["countCommenets"]);
    commenets = json["commenets"] is List ? json["commenets"] as List : null;
    reviews = json["reviews"] is List ? json["reviews"] as List : null;
    reviewsCount = jsonInt(json["reviews_count"]);
    isFavourite = jsonBool(json["isFavourite"]);
    model = jsonString(json["model"]);
    marka = jsonString(json["marka"]);
    type = jsonString(json["type"]);
    createdAt = jsonString(json["created_at"]);
    views = jsonInt(json["views"]);
    shippingType = jsonString(json["shipping_type"]);
    condition = jsonString(json["condition"]);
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
    jsonData["status"] = status;
    jsonData["price"] = price;
    jsonData["old_price"] = oldPrice;
    jsonData["currency"] = currency;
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
      jsonData["images"] = images;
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
    jsonData["views"] = views;
    jsonData["shipping_type"] = shippingType;
    jsonData["condition"] = condition;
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
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    image = jsonString(json["image"]);
    phone = jsonString(json["phone"]);
    rating = jsonInt(json["rating"]);
    reviewsCount = jsonInt(json["reviews_count"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["image"] = image;
    jsonData["phone"] = phone;
    jsonData["rating"] = rating;
    jsonData["reviews_count"] = reviewsCount;
    return jsonData;
  }
}
