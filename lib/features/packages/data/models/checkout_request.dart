/// The `subscriptions/checkout` payload.
///
/// Wallet checkout sends `{package_id, payment_method}` as JSON; a transfer
/// checkout sends the same fields plus the receipt image as multipart.
class CheckoutRequest {
  const CheckoutRequest({
    required this.packageId,
    required this.paymentMethod,
    this.receiptPath,
  });

  /// Paid from the in-app wallet balance.
  const CheckoutRequest.wallet({required int packageId})
    : this(packageId: packageId, paymentMethod: walletMethod);

  static const String walletMethod = 'wallet';

  final int packageId;

  /// `wallet`, or the code of one of the transfer payment methods.
  final String paymentMethod;

  /// Local path of the transfer receipt image; null for a wallet checkout.
  final String? receiptPath;

  bool get hasReceipt => receiptPath?.trim().isNotEmpty ?? false;

  Map<String, dynamic> toJson() => {
    'package_id': packageId,
    'payment_method': paymentMethod,
  };

  @override
  String toString() =>
      'CheckoutRequest(packageId: $packageId, paymentMethod: $paymentMethod, '
      'hasReceipt: $hasReceipt)';
}
