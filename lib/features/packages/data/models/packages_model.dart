import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
/// Features arrive as a list of strings, a list of `{title|name|...}` maps,
/// or one bullet-separated string. Blank entries are dropped.
List<String>? _asFeatureList(dynamic value) {
  if (value is List) {
    return value
        .map((item) {
          if (item is Map) {
            return (item['title'] ??
                    item['name'] ??
                    item['feature'] ??
                    item['text'])
                ?.toString()
                .trim();
          }
          return item?.toString().trim();
        })
        .whereType<String>()
        .where((item) => item.isNotEmpty)
        .toList();
  }
  if (value is String && value.trim().isNotEmpty) {
    return value
        .split(RegExp(r'\n|•|-'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
  return null;
}

/// Packages envelope: `{ status, message, data: { packages: [...] } }`.
class PackagesModel {
  bool? status;
  String? message;
  PackagesData? data;

  PackagesModel({this.status, this.message, this.data});

  PackagesModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = json['data'];
    data = raw is Map
        ? PackagesData.fromJson(Map<String, dynamic>.from(raw))
        : null;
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

class PackagesData {
  List<Package>? packages;

  PackagesData({this.packages});

  PackagesData.fromJson(Map<String, dynamic> json) {
    final raw = json['packages'];
    packages = raw is List
        ? raw
              .whereType<Map>()
              .map((item) => Package.fromJson(Map<String, dynamic>.from(item)))
              .toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (packages != null) {
      jsonData['packages'] = packages?.map((item) => item.toJson()).toList();
    }
    return jsonData;
  }
}

/// One subscription package, with the user's own subscription to it
/// ([isSubscribed], [endsAt], [remainingAds]) when there is one.
class Package {
  int? id;
  String? code;
  String? name;
  String? description;
  double? price;
  String? currency;
  int? durationDays;
  int? adsLimit;
  bool? isFree;
  bool? isSubscribed;
  String? endsAt;
  int? remainingAds;
  List<String>? features;

  Package({
    this.id,
    this.code,
    this.name,
    this.description,
    this.price,
    this.currency,
    this.durationDays,
    this.adsLimit,
    this.isFree,
    this.isSubscribed,
    this.endsAt,
    this.remainingAds,
    this.features,
  });

  Package.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json['id']);
    code = jsonString(json['code']);
    name = jsonString(json['name']);
    description = jsonString(json['description']);
    price = jsonDouble(json['price']);
    currency = jsonString(json['currency']);
    durationDays = jsonInt(json['duration_days']);
    adsLimit = jsonInt(json['ads_limit']);
    isFree = jsonBool(json['is_free']);
    // The API spells this key "is_subscriped".
    isSubscribed = jsonBool(json['is_subscriped']);
    endsAt = jsonString(json['ends_at']);
    remainingAds = jsonInt(json['remaining_ads']);
    features = _asFeatureList(json['features']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['id'] = id;
    jsonData['code'] = code;
    jsonData['name'] = name;
    jsonData['description'] = description;
    jsonData['price'] = price;
    jsonData['currency'] = currency;
    jsonData['duration_days'] = durationDays;
    jsonData['ads_limit'] = adsLimit;
    jsonData['is_free'] = isFree;
    jsonData['is_subscriped'] = isSubscribed;
    jsonData['ends_at'] = endsAt;
    jsonData['remaining_ads'] = remainingAds;
    jsonData['features'] = features;
    return jsonData;
  }
}

extension PackageX on Package {
  /// True while this is the user's subscribed package, it still has ads
  /// (`remaining_ads > 0`) and `ends_at` hasn't arrived yet.
  bool get isActiveWithAds {
    if (isSubscribed != true) return false;

    final remaining = remainingAds;
    if (remaining != null && remaining <= 0) return false;

    final end = endsAtDate;
    if (end != null && !end.isAfter(DateTime.now())) return false;
    return true;
  }

  /// `ends_at` as a moment; a date-only value ("2026-12-31") lasts until the
  /// end of that day. Null when it is missing or unreadable.
  DateTime? get endsAtDate {
    final text = endsAt?.trim();
    if (text == null || text.isEmpty) return null;
    if (text.length == 10) {
      final day = DateTime.tryParse(text);
      if (day != null) {
        return DateTime(day.year, day.month, day.day, 23, 59, 59);
      }
    }
    return DateTime.tryParse(text);
  }

  /// [durationDays] snapped to one of the duration tabs (1 / 3 / 6 / 12
  /// months); null when the package has no duration.
  int? get durationMonths {
    final days = durationDays;
    if (days == null) return null;

    const exact = {30: 1, 90: 3, 180: 6, 360: 12, 365: 12};
    final exactMonths = exact[days];
    if (exactMonths != null) return exactMonths;

    const tabs = [1, 3, 6, 12];
    final approx = (days / 30).round();
    var nearest = tabs.first;
    for (final tab in tabs) {
      if ((tab - approx).abs() < (nearest - approx).abs()) nearest = tab;
    }
    return nearest;
  }
}
