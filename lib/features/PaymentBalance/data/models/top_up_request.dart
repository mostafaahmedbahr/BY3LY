/// The `wallet/top-up` payload: a transfer of [amount] by [paymentMethod],
/// proven by the receipt image at [receiptPath].
///
/// [idempotencyKey] is sent both as the `Idempotency-Key` header and as a
/// form field, so a retried request never credits the wallet twice.
class TopUpRequest {
  const TopUpRequest({
    required this.amount,
    required this.paymentMethod,
    required this.receiptPath,
    required this.idempotencyKey,
    this.transferReference,
  });

  /// A decimal string, already normalised by `TopUpAmount.normalize`.
  final String amount;

  /// The code of one of the transfer payment methods.
  final String paymentMethod;

  /// Local path of the transfer receipt image.
  final String receiptPath;

  final String idempotencyKey;

  /// The transaction number the user copied from their transfer, if any.
  final String? transferReference;

  String? get _reference {
    final text = transferReference?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// What identifies the same logical top-up across retries: the receipt
  /// may be re-picked, but the same amount, method and reference reuse the
  /// idempotency key.
  String get fingerprint => '$amount|$paymentMethod|${_reference ?? ''}';

  /// The form fields, without the receipt file.
  Map<String, dynamic> toFields() => {
    'amount': amount,
    'payment_method': paymentMethod,
    'idempotency_key': idempotencyKey,
    if (_reference != null) 'transfer_reference': _reference,
  };

  @override
  String toString() =>
      'TopUpRequest(amount: $amount, paymentMethod: $paymentMethod, '
      'hasReference: ${_reference != null})';
}
