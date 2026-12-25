import 'package:by3ly/core/general_models/json_value.dart';

class SeeAllBestViewModel {
  bool? status;
  String? message;
  Data? data;

  SeeAllBestViewModel({this.status, this.message, this.data});

  SeeAllBestViewModel.fromJson(Map<String, dynamic> json) {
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

/// Laravel-style pagination returned by `bestAllView` (10 per page).
class Pagination {
  int? total;
  int? perPage;
  int? currentPage;
  int? totalPages;

  Pagination({this.total, this.perPage, this.currentPage, this.totalPages});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = jsonInt(json["total"]);
    perPage = jsonInt(json["per_page"]);
    currentPage = jsonInt(json["current_page"]);
    totalPages = jsonInt(json["total_pages"]) ?? jsonInt(json["last_page"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["total"] = total;
    jsonData["per_page"] = perPage;
    jsonData["current_page"] = currentPage;
    jsonData["total_pages"] = totalPages;
    return jsonData;
  }
}

class Products {
  int? id;
  String? uniqueNumber;
  String? name;
  String? desc;
  String? price;

  /// Discount amount, not a percentage.
  int? discount;
  double? finalPrice;
  String? image;
  List<Images>? images;
  int? rate;
  int? sellerRate;
  int? countCommenets;
  List<dynamic>? commenets;
  bool? isFavourite;
  String? model;
  String? marka;
  String? type;
  int? view;
  int? sellerId;
  String? sellerName;
  String? sellerImage;
  String? sellerPhone;
  String? lat;
  String? long;
  int? status;
  int? negotiable;
  int? communication;
  String? address;
  String? createdAt;
  bool? isUrgent;
  int? views;

  Products({
    this.id,
    this.uniqueNumber,
    this.name,
    this.desc,
    this.price,
    this.discount,
    this.finalPrice,
    this.image,
    this.images,
    this.rate,
    this.sellerRate,
    this.countCommenets,
    this.commenets,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.view,
    this.sellerId,
    this.sellerName,
    this.sellerImage,
    this.sellerPhone,
    this.lat,
    this.long,
    this.status,
    this.negotiable,
    this.communication,
    this.address,
    this.createdAt,
    this.isUrgent,
    this.views,
  });

  Products.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    uniqueNumber = jsonString(json["unique_number"]);
    name = jsonString(json["name"]);
    desc = jsonString(json["desc"]);
    price = jsonString(json["price"]);
    discount = jsonInt(json["discount"]);
    finalPrice = jsonDouble(json["final_price"]);
    image = jsonString(json["image"]);
    images = jsonList(json["images"], Images.fromJson);
    rate = jsonInt(json["rate"]);
    sellerRate = jsonInt(json["seller_rate"]);
    countCommenets = jsonInt(json["countCommenets"]);
    commenets = json["commenets"] is List ? json["commenets"] as List : null;
    isFavourite = jsonBool(json["isFavourite"]);
    model = jsonString(json["model"]);
    marka = jsonString(json["marka"]);
    type = jsonString(json["type"]);
    view = jsonInt(json["view"]);
    sellerId = jsonInt(json["seller_id"]);
    sellerName = jsonString(json["seller_name"]);
    sellerImage = jsonString(json["seller_image"]);
    sellerPhone = jsonString(json["seller_phone"]);
    lat = jsonString(json["lat"]);
    long = jsonString(json["long"]);
    status = jsonInt(json["status"]);
    negotiable = jsonInt(json["negotiable"]);
    communication = jsonInt(json["communication"]);
    address = jsonString(json["address"]);
    createdAt = jsonString(json["created_at"]);
    isUrgent = jsonBool(json["is_urgent"]);
    views = jsonInt(json["views"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["unique_number"] = uniqueNumber;
    jsonData["name"] = name;
    jsonData["desc"] = desc;
    jsonData["price"] = price;
    jsonData["discount"] = discount;
    jsonData["final_price"] = finalPrice;
    jsonData["image"] = image;
    if (images != null) {
      jsonData["images"] = images?.map((e) => e.toJson()).toList();
    }
    jsonData["rate"] = rate;
    jsonData["seller_rate"] = sellerRate;
    jsonData["countCommenets"] = countCommenets;
    if (commenets != null) {
      jsonData["commenets"] = commenets;
    }
    jsonData["isFavourite"] = isFavourite;
    jsonData["model"] = model;
    jsonData["marka"] = marka;
    jsonData["type"] = type;
    jsonData["view"] = view;
    jsonData["seller_id"] = sellerId;
    jsonData["seller_name"] = sellerName;
    jsonData["seller_image"] = sellerImage;
    jsonData["seller_phone"] = sellerPhone;
    jsonData["lat"] = lat;
    jsonData["long"] = long;
    jsonData["status"] = status;
    jsonData["negotiable"] = negotiable;
    jsonData["communication"] = communication;
    jsonData["address"] = address;
    jsonData["created_at"] = createdAt;
    jsonData["is_urgent"] = isUrgent;
    jsonData["views"] = views;
    return jsonData;
  }
}

class Images {
  int? id;
  String? image;

  Images({this.id, this.image});

  Images.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    image = jsonString(json["image"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["image"] = image;
    return jsonData;
  }
}
