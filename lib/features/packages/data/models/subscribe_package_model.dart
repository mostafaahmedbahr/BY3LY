import 'package:by3ly/core/general_models/json_value.dart';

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

/// Checkout envelope:
/// `{ status, message, data: { subscription, payment_url, is_paid } }`.
class SubscribePackageModel {
  final bool? status;
  final String? message;
  final SubscribeData? data;

  SubscribePackageModel({this.status, this.message, this.data});

  factory SubscribePackageModel.fromJson(Map<String, dynamic> json) {
    return SubscribePackageModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      data: json['data'] is Map
          ? SubscribeData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message, 'data': data?.toJson()};
  }
}

class SubscribeData {
  final Subscription? subscription;
  final String? paymentUrl;
  final bool? isPaid;

  SubscribeData({this.subscription, this.paymentUrl, this.isPaid});

  factory SubscribeData.fromJson(Map<String, dynamic> json) {
    return SubscribeData(
      subscription: json['subscription'] is Map
          ? Subscription.fromJson(
              Map<String, dynamic>.from(json['subscription']),
            )
          : null,
      paymentUrl: jsonString(json['payment_url']),
      isPaid: jsonBool(json['is_paid']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subscription': subscription?.toJson(),
      'payment_url': paymentUrl,
      'is_paid': isPaid,
    };
  }
}

/// The subscription the checkout created.
class Subscription {
  final int? id;
  final String? status;
  final double? price;
  final String? currency;
  final String? paymentMethod;
  final String? transferReference;
  final String? receiptUrl;
  final String? startsAt;
  final String? endsAt;
  final int? usedAds;
  final int? remainingAds;
  final int? adsLimit;
  final bool? isExpired;
  final SubscriptionPackage? package;

  Subscription({
    this.id,
    this.status,
    this.price,
    this.currency,
    this.paymentMethod,
    this.transferReference,
    this.receiptUrl,
    this.startsAt,
    this.endsAt,
    this.usedAds,
    this.remainingAds,
    this.adsLimit,
    this.isExpired,
    this.package,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: jsonInt(json['id']),
      status: jsonString(json['status']),
      price: jsonDouble(json['price']),
      currency: jsonString(json['currency']),
      paymentMethod: jsonString(json['payment_method']),
      transferReference: jsonString(json['transfer_reference']),
      receiptUrl: jsonString(json['receipt_url']),
      startsAt: jsonString(json['starts_at']),
      endsAt: jsonString(json['ends_at']),
      usedAds: jsonInt(json['used_ads']),
      remainingAds: jsonInt(json['remaining_ads']),
      adsLimit: jsonInt(json['ads_limit']),
      isExpired: jsonBool(json['is_expired']),
      package: json['package'] is Map
          ? SubscriptionPackage.fromJson(
              Map<String, dynamic>.from(json['package']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'price': price,
      'currency': currency,
      'payment_method': paymentMethod,
      'transfer_reference': transferReference,
      'receipt_url': receiptUrl,
      'starts_at': startsAt,
      'ends_at': endsAt,
      'used_ads': usedAds,
      'remaining_ads': remainingAds,
      'ads_limit': adsLimit,
      'is_expired': isExpired,
      'package': package?.toJson(),
    };
  }
}

/// The package a [Subscription] belongs to.
class SubscriptionPackage {
  final int? id;
  final String? code;
  final String? name;
  final String? description;
  final int? durationDays;
  final int? adsLimit;
  final List<String>? features;

  SubscriptionPackage({
    this.id,
    this.code,
    this.name,
    this.description,
    this.durationDays,
    this.adsLimit,
    this.features,
  });

  factory SubscriptionPackage.fromJson(Map<String, dynamic> json) {
    return SubscriptionPackage(
      id: jsonInt(json['id']),
      code: jsonString(json['code']),
      name: jsonString(json['name']),
      description: jsonString(json['description']),
      durationDays: jsonInt(json['duration_days']),
      adsLimit: jsonInt(json['ads_limit']),
      features: _asFeatureList(json['features']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'description': description,
      'duration_days': durationDays,
      'ads_limit': adsLimit,
      'features': features,
    };
  }
}
