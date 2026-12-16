import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
class ProfileModel {
  bool? status;
  String? message;
  Data? data;

  ProfileModel({this.status, this.message, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    data = raw is Map ? Data.fromJson(Map<String, dynamic>.from(raw)) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = <String, dynamic>{};
    result["status"] = status;
    result["message"] = message;
    if (data != null) {
      result["data"] = data?.toJson();
    }
    return result;
  }
}

class Data {
  User? user;
  bool? isActive;
  bool? requiresOtp;

  Data({this.user, this.isActive, this.requiresOtp});

  Data.fromJson(Map<String, dynamic> json) {
    final rawUser = json["user"];
    user = rawUser is Map
        ? User.fromJson(Map<String, dynamic>.from(rawUser))
        : null;
    isActive = jsonBool(json["isActive"]);
    requiresOtp = jsonBool(json["requires_otp"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (user != null) {
      data["user"] = user?.toJson();
    }
    data["isActive"] = isActive;
    data["requires_otp"] = requiresOtp;
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? contactMethod;
  String? contactPhone;
  String? storeName;
  String? storeAddress;
  dynamic age;
  String? image;
  String? token;
  int? walletBalance;
  String? walletCurrency;
  bool? paymentAvailable;

  /// Ads the user can still publish for free (package + monthly free ads).
  int? adsLimit;
  SubscriptionPackage? subscriptionPackage;
  MonthlyFreeAds? monthlyFreeAds;
  int? centerId;
  int? cityId;
  String? cityName;
  String? centerName;
  String? registrationSource;
  String? createdAt;

  User({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.contactMethod,
    this.contactPhone,
    this.storeName,
    this.storeAddress,
    this.age,
    this.image,
    this.token,
    this.walletBalance,
    this.walletCurrency,
    this.paymentAvailable,
    this.adsLimit,
    this.subscriptionPackage,
    this.monthlyFreeAds,
    this.centerId,
    this.cityId,
    this.cityName,
    this.centerName,
    this.registrationSource,
    this.createdAt,
  });

  /// Server-controlled payment switch. An absent/null field keeps payments
  /// enabled so older API versions don't accidentally turn them off.
  bool get isPaymentAvailable => paymentAvailable ?? true;

  /// While `ads_limit > 0` the user publishes ads directly, with no
  /// payment step.
  bool get canPublishFree => (adsLimit ?? 0) > 0;

  User.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    email = jsonString(json["email"]);
    phone = jsonString(json["phone"]);
    contactMethod = jsonString(json["contact_method"]);
    contactPhone = jsonString(json["contact_phone"]);
    storeName = jsonString(json["store_name"]);
    storeAddress = jsonString(json["store_address"]);
    age = json["age"];
    image = jsonString(json["image"]);
    token = jsonString(json["token"]);
    walletBalance = jsonInt(json["wallet_balance"]);
    walletCurrency = jsonString(json["wallet_currency"]);
    paymentAvailable = jsonBool(json["payment_available"]);
    adsLimit = jsonInt(json["ads_limit"]);
    final rawPackage = json["subscription_package"];
    subscriptionPackage = rawPackage is Map
        ? SubscriptionPackage.fromJson(Map<String, dynamic>.from(rawPackage))
        : null;
    final rawFreeAds = json["monthly_free_ads"];
    monthlyFreeAds = rawFreeAds is Map
        ? MonthlyFreeAds.fromJson(Map<String, dynamic>.from(rawFreeAds))
        : null;
    centerId = jsonInt(json["center_id"]);
    cityId = jsonInt(json["city_id"]);
    cityName = jsonString(json["cityName"]);
    centerName = jsonString(json["centerName"]);
    registrationSource = jsonString(json["registration_source"]);
    createdAt = jsonString(json["created_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["name"] = name;
    data["email"] = email;
    data["phone"] = phone;
    data["contact_method"] = contactMethod;
    data["contact_phone"] = contactPhone;
    data["store_name"] = storeName;
    data["store_address"] = storeAddress;
    data["age"] = age;
    data["image"] = image;
    data["token"] = token;
    data["wallet_balance"] = walletBalance;
    data["wallet_currency"] = walletCurrency;
    data["payment_available"] = paymentAvailable;
    data["ads_limit"] = adsLimit;
    if (subscriptionPackage != null) {
      data["subscription_package"] = subscriptionPackage?.toJson();
    }
    if (monthlyFreeAds != null) {
      data["monthly_free_ads"] = monthlyFreeAds?.toJson();
    }
    data["center_id"] = centerId;
    data["city_id"] = cityId;
    data["cityName"] = cityName;
    data["centerName"] = centerName;
    data["registration_source"] = registrationSource;
    data["created_at"] = createdAt;
    return data;
  }
}

class SubscriptionPackage {
  int? id;
  String? code;
  String? name;
  String? description;
  int? price;
  String? currency;
  int? durationDays;
  int? adsLimit;
  List<String>? features;

  SubscriptionPackage({
    this.id,
    this.code,
    this.name,
    this.description,
    this.price,
    this.currency,
    this.durationDays,
    this.adsLimit,
    this.features,
  });

  SubscriptionPackage.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    code = jsonString(json["code"]);
    name = jsonString(json["name"]);
    description = jsonString(json["description"]);
    price = jsonInt(json["price"]);
    currency = jsonString(json["currency"]);
    durationDays = jsonInt(json["duration_days"]);
    adsLimit = jsonInt(json["ads_limit"]);
    final rawFeatures = json["features"];
    features = rawFeatures is List
        ? rawFeatures.map((e) => e.toString()).toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["code"] = code;
    data["name"] = name;
    data["description"] = description;
    data["price"] = price;
    data["currency"] = currency;
    data["duration_days"] = durationDays;
    data["ads_limit"] = adsLimit;
    if (features != null) {
      data["features"] = features;
    }
    return data;
  }
}

class MonthlyFreeAds {
  int? limit;
  int? used;
  int? remaining;
  String? startsAt;
  String? expiresAt;

  MonthlyFreeAds({
    this.limit,
    this.used,
    this.remaining,
    this.startsAt,
    this.expiresAt,
  });

  MonthlyFreeAds.fromJson(Map<String, dynamic> json) {
    limit = jsonInt(json["limit"]);
    used = jsonInt(json["used"]);
    remaining = jsonInt(json["remaining"]);
    startsAt = jsonString(json["starts_at"]);
    expiresAt = jsonString(json["expires_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["limit"] = limit;
    data["used"] = used;
    data["remaining"] = remaining;
    data["starts_at"] = startsAt;
    data["expires_at"] = expiresAt;
    return data;
  }
}
