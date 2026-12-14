/// GET /api/ad-publishing-settings: the fixed publishing fee and the
/// transfer accounts it can be paid to (same shape the website reads).
class AdPublishingSettingsModel {
  const AdPublishingSettingsModel({
    this.price,
    this.currency,
    this.paymentMethods = const [],
  });

  factory AdPublishingSettingsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final raw = data is Map<String, dynamic> ? data : json;
    final methods = raw['payment_methods'];
    return AdPublishingSettingsModel(
      price: _asDouble(raw['price']),
      currency: raw['currency']?.toString(),
      paymentMethods: methods is List
          ? methods
                .whereType<Map<String, dynamic>>()
                .map(AdPublishingPaymentMethod.fromJson)
                .toList()
          : const [],
    );
  }

  final double? price;
  final String? currency;
  final List<AdPublishingPaymentMethod> paymentMethods;

  /// Nothing to pay: no fee is configured.
  bool get isFree => (price ?? 0) <= 0;

  /// Display label for the currency ("EGP" → "ج.م").
  String get currencyLabel => switch (currency) {
    null || '' || 'EGP' => 'ج.م',
    final other => other,
  };

  /// "10 ج.م", or null when the price is missing.
  String? get priceLabel =>
      price == null ? null : '${formatAmount(price)} $currencyLabel';
}

class AdPublishingPaymentMethod {
  const AdPublishingPaymentMethod({this.code, this.account});

  factory AdPublishingPaymentMethod.fromJson(Map<String, dynamic> json) =>
      AdPublishingPaymentMethod(
        code: json['code']?.toString(),
        account: json['account']?.toString(),
      );

  final String? code;
  final String? account;
}

/// "10" for 10.0, "10.5" for 10.5, "..." while unknown.
String formatAmount(num? value) {
  if (value == null) return '...';
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
