import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends ids, counts and flags as int, String
// or bool depending on the endpoint, so every scalar is normalised before it
// reaches a typed field. One malformed entry must never take the whole
// response down.
/// `GET sellerProduct` envelope. The seller and one page of their products
/// sit at `data`.
class ProductSellerModel {
  bool? status;
  String? message;
  ProductSellerData? data;

  ProductSellerModel({this.status, this.message, this.data});

  ProductSellerModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = jsonMap(json['data']);
    data = raw == null ? null : ProductSellerData.fromJson(raw);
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

/// The seller, one page of their products and where that page sits.
class ProductSellerData {
  Seller? seller;
  List<SellerProduct>? products;
  SellerPagination? pagination;

  ProductSellerData({this.seller, this.products, this.pagination});

  ProductSellerData.fromJson(Map<String, dynamic> json) {
    final rawSeller = jsonMap(json['seller']);
    seller = rawSeller == null ? null : Seller.fromJson(rawSeller);
    products = jsonList(json['products'], SellerProduct.fromJson);
    final rawPagination = jsonMap(json['pagination']);
    pagination = rawPagination == null
        ? null
        : SellerPagination.fromJson(rawPagination);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (seller != null) {
      jsonData['seller'] = seller?.toJson();
    }
    if (products != null) {
      jsonData['products'] = products
          ?.map((product) => product.toJson())
          .toList();
    }
    if (pagination != null) {
      jsonData['pagination'] = pagination?.toJson();
    }
    return jsonData;
  }
}

class SellerPagination {
  int? total;
  int? perPage;
  int? currentPage;
  int? totalPages;

  SellerPagination({
    this.total,
    this.perPage,
    this.currentPage,
    this.totalPages,
  });

  SellerPagination.fromJson(Map<String, dynamic> json) {
    total = jsonInt(json['total']);
    perPage = jsonInt(json['per_page']);
    currentPage = jsonInt(json['current_page']);
    totalPages = jsonInt(json['total_pages']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['total'] = total;
    jsonData['per_page'] = perPage;
    jsonData['current_page'] = currentPage;
    jsonData['total_pages'] = totalPages;
    return jsonData;
  }
}

/// One of the seller's ads. The backend spells some keys oddly
/// (`countCommenets`, `commenets`, `marka`); they are kept as sent.
class SellerProduct {
  int? id;
  String? name;
  String? desc;
  String? description;
  int? discount;
  double? finalPrice;
  bool? isNegotiable;
  bool? isUrgent;
  bool? isPaused;

  /// The ad's publication status; see `isFeatured` in product_badges.dart.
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
  dynamic condition;
  dynamic conditionLabel;
  String? listingType;
  String? listingTypeLabel;
  dynamic furnishing;
  dynamic furnishingLabel;
  SellerProductOwner? seller;
  String? image;
  String? location;
  int? cityId;
  int? centerId;
  int? categoryId;
  String? categoryType;
  int? subCategoryId;
  String? subCategory;
  String? date;
  List<SellerProductImage>? images;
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
  int? views;

  SellerProduct({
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
    this.views,
  });

  SellerProduct.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    desc = jsonString(json['desc']);
    description = jsonString(json['description']);
    discount = jsonInt(json['discount']);
    finalPrice = jsonDouble(json['final_price']);
    isNegotiable = jsonBool(json['is_negotiable']);
    isUrgent = jsonBool(json['is_urgent']);
    isPaused = jsonBool(json['is_paused']);
    status = jsonInt(json['status']);
    paymentMethod = json['payment_method'];
    paymentStatus = json['payment_status'];
    publicationFee = json['publication_fee'];
    transferReference = json['transfer_reference'];
    receiptUrl = json['receipt_url'];
    price = jsonString(json['price']);
    oldPrice = json['old_price'];
    currency = jsonString(json['currency']);
    shippingType = json['shipping_type'];
    shippingTypeLabel = json['shipping_type_label'];
    condition = json['condition'];
    conditionLabel = json['condition_label'];
    listingType = jsonString(json['listing_type']);
    listingTypeLabel = jsonString(json['listing_type_label']);
    furnishing = json['furnishing'];
    furnishingLabel = json['furnishing_label'];
    final rawSeller = jsonMap(json['seller']);
    seller = rawSeller == null ? null : SellerProductOwner.fromJson(rawSeller);
    image = jsonString(json['image']);
    location = jsonString(json['location']);
    cityId = jsonInt(json['city_id']);
    centerId = jsonInt(json['center_id']);
    categoryId = jsonInt(json['category_id']);
    categoryType = jsonString(json['category_type']);
    subCategoryId = jsonInt(json['sub_category_id']);
    subCategory = jsonString(json['sub_category']);
    date = jsonString(json['date']);
    images = jsonList(json['images'], SellerProductImage.fromJson);
    rate = jsonString(json['rate']);
    countCommenets = jsonInt(json['countCommenets']);
    commenets = _asRawList(json['commenets']);
    reviews = _asRawList(json['reviews']);
    reviewsCount = jsonInt(json['reviews_count']);
    isFavourite = jsonBool(json['isFavourite']);
    model = jsonString(json['model']);
    marka = jsonString(json['marka']);
    type = jsonString(json['type']);
    createdAt = jsonString(json['created_at']);
    views = jsonInt(json['views']);
  }

  /// The list as sent, or empty when the key is missing or not a list.
  static List<dynamic> _asRawList(dynamic value) =>
      value is List ? List<dynamic>.from(value) : <dynamic>[];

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
    jsonData['is_paused'] = isPaused;
    jsonData['status'] = status;
    jsonData['payment_method'] = paymentMethod;
    jsonData['payment_status'] = paymentStatus;
    jsonData['publication_fee'] = publicationFee;
    jsonData['transfer_reference'] = transferReference;
    jsonData['receipt_url'] = receiptUrl;
    jsonData['price'] = price;
    jsonData['old_price'] = oldPrice;
    jsonData['currency'] = currency;
    jsonData['shipping_type'] = shippingType;
    jsonData['shipping_type_label'] = shippingTypeLabel;
    jsonData['condition'] = condition;
    jsonData['condition_label'] = conditionLabel;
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
    jsonData['category_id'] = categoryId;
    jsonData['category_type'] = categoryType;
    jsonData['sub_category_id'] = subCategoryId;
    jsonData['sub_category'] = subCategory;
    jsonData['date'] = date;
    if (images != null) {
      jsonData['images'] = images?.map((image) => image.toJson()).toList();
    }
    jsonData['rate'] = rate;
    jsonData['countCommenets'] = countCommenets;
    if (commenets != null) {
      jsonData['commenets'] = commenets;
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

class SellerProductImage {
  int? id;
  String? image;

  SellerProductImage({this.id, this.image});

  SellerProductImage.fromJson(Map<String, dynamic> json) {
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

/// The seller as embedded in each [SellerProduct]: [Seller] without the
/// products count.
class SellerProductOwner {
  int? id;
  String? name;
  String? image;
  String? phone;
  String? contactMethod;
  bool? canChat;
  bool? canCall;
  String? storeName;
  double? rating;
  int? reviewsCount;

  SellerProductOwner({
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

  SellerProductOwner.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    image = jsonString(json['image']);
    phone = jsonString(json['phone']);
    contactMethod = jsonString(json['contact_method']);
    canChat = jsonBool(json['can_chat']);
    canCall = jsonBool(json['can_call']);
    storeName = jsonString(json['store_name']);
    rating = jsonDouble(json['rating']);
    reviewsCount = jsonInt(json['reviews_count']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['name'] = name;
    jsonData['image'] = image;
    jsonData['phone'] = phone;
    jsonData['contact_method'] = contactMethod;
    jsonData['can_chat'] = canChat;
    jsonData['can_call'] = canCall;
    jsonData['store_name'] = storeName;
    jsonData['rating'] = rating;
    jsonData['reviews_count'] = reviewsCount;
    return jsonData;
  }
}

/// The seller whose profile is shown.
class Seller {
  int? id;
  String? name;
  String? phone;
  String? contactMethod;
  bool? canChat;
  bool? canCall;
  String? storeName;
  String? image;
  double? rating;
  int? reviewsCount;
  int? productsCount;

  Seller({
    this.id,
    this.name,
    this.phone,
    this.contactMethod,
    this.canChat,
    this.canCall,
    this.storeName,
    this.image,
    this.rating,
    this.reviewsCount,
    this.productsCount,
  });

  Seller.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    name = jsonString(json['name']);
    phone = jsonString(json['phone']);
    contactMethod = jsonString(json['contact_method']);
    canChat = jsonBool(json['can_chat']);
    canCall = jsonBool(json['can_call']);
    storeName = jsonString(json['store_name']);
    image = jsonString(json['image']);
    rating = jsonDouble(json['rating']);
    reviewsCount = jsonInt(json['reviews_count']);
    productsCount = jsonInt(json['products_count']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['name'] = name;
    jsonData['phone'] = phone;
    jsonData['contact_method'] = contactMethod;
    jsonData['can_chat'] = canChat;
    jsonData['can_call'] = canCall;
    jsonData['store_name'] = storeName;
    jsonData['image'] = image;
    jsonData['rating'] = rating;
    jsonData['reviews_count'] = reviewsCount;
    jsonData['products_count'] = productsCount;
    return jsonData;
  }
}

extension SellerX on Seller {
  /// The store name, trimmed; null when the seller has none.
  String? get displayStoreName {
    final name = storeName?.trim() ?? '';
    return name.isEmpty ? null : name;
  }
}
