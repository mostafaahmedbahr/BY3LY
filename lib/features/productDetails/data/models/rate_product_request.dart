/// The `POST rateProduct` payload.
class RateProductRequest {
  const RateProductRequest({
    required this.productId,
    required this.rate,
    required this.comment,
  });

  final int productId;

  /// Stars, 1 to 5.
  final int rate;

  final String comment;

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'rate': rate,
    // The backend spells this key "commenet".
    'commenet': comment,
  };

  @override
  String toString() => 'RateProductRequest(productId: $productId, rate: $rate)';
}
