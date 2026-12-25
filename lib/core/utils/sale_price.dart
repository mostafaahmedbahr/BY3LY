/// The price after the discount, formatted like the API formats [price]
/// ("1,485.00"), or null when there is no discount to show.
///
/// [finalPrice] is computed by the server; [discount] is an amount, not a
/// percentage, and is only used when [finalPrice] is missing.
String? salePriceOf(String? price, double? finalPrice, int? discount) {
  final listed = _parse(price);
  if (listed == null) return null;
  final sale = finalPrice ?? listed - (discount ?? 0);
  if (sale <= 0 || sale >= listed) return null;
  return _format(sale);
}

/// How much [salePrice] takes off [price]: "200 (10%)", with [currency]
/// after the amount when given. Null when there is no discount.
///
/// The percentage is left out when it rounds to zero.
String? discountLabelOf(String? price, String? salePrice, {String? currency}) {
  final listed = _parse(price);
  final sale = _parse(salePrice);
  if (listed == null || sale == null || sale >= listed) return null;

  final amount = _format(listed - sale).replaceFirst(RegExp(r'\.00$'), '');
  final percent = ((listed - sale) / listed * 100).round().clamp(0, 99);
  return [
    amount,
    if (currency != null && currency.isNotEmpty) currency,
    if (percent > 0) '($percent%)',
  ].join(' ');
}

double? _parse(String? price) =>
    double.tryParse(price?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '');

/// "13800" as "13,800.00".
String _format(double value) {
  final text = value.toStringAsFixed(2);
  final grouped = text
      .substring(0, text.length - 3)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
  return '$grouped${text.substring(text.length - 3)}';
}
