/// The `PATCH settings` payload.
///
/// The store fields are only sent when known: the backend keeps the current
/// value of any key that is omitted.
class UpdateSettingsRequest {
  const UpdateSettingsRequest({
    required this.contactMethod,
    required this.contactPhone,
    required this.notifyNewProducts,
    this.storeName,
    this.storeAddress,
  });

  /// One of the `value`s of the backend's `contact_methods`.
  final String contactMethod;

  final String contactPhone;

  final bool notifyNewProducts;

  final String? storeName;

  final String? storeAddress;

  Map<String, dynamic> toJson() => {
    'contact_method': contactMethod,
    'contact_phone': contactPhone,
    'notify_new_products': notifyNewProducts,
    if (storeName != null) 'store_name': storeName,
    if (storeAddress != null) 'store_address': storeAddress,
  };

  @override
  String toString() =>
      'UpdateSettingsRequest(contactMethod: $contactMethod, '
      'notifyNewProducts: $notifyNewProducts)';
}
