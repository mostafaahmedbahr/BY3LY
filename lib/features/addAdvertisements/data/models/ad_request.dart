import 'dart:io';

import 'package:dio/dio.dart';

/// The ad fields shared by create and edit, sent as multipart form data.
class AdRequest {
  const AdRequest({
    required this.name,
    required this.description,
    required this.price,
    this.discount,
    required this.isNegotiable,
    required this.isUrgent,
    required this.categoryId,
    required this.subCategoryId,
    required this.shippingType,
    required this.condition,
    required this.cityId,
    required this.centerId,
    this.images = const [],
    this.keptImageUrls = const [],
  });

  final String name;
  final String description;
  final String price;

  /// Discount amount (not a percentage); omitted when empty.
  final String? discount;
  final bool isNegotiable;
  final bool isUrgent;
  final int categoryId;
  final int subCategoryId;

  /// 'free' or 'paid'.
  final String shippingType;

  /// 'new' or 'used'.
  final String condition;
  final int cityId;
  final int centerId;

  /// Newly picked images only.
  final List<File> images;

  /// Edit only: images already on the server that must be uploaded again,
  /// oldest first. `editAds` replaces all the images with the uploaded ones,
  /// and keeps them when none is uploaded, so this is empty when the images
  /// did not change.
  final List<String> keptImageUrls;

  Map<String, dynamic> toFields() => {
    'name': name,
    'description': description,
    'price': price,
    if (discount != null && discount!.trim().isNotEmpty)
      'discount': discount!.trim(),
    'is_negotiable': isNegotiable ? 1 : 0,
    'is_urgent': isUrgent ? 1 : 0,
    'listing_type': 'sale',
    'category_id': categoryId,
    'sub_category_id': subCategoryId,
    'shipping_type': shippingType,
    'condition': condition,
    'city_id': cityId,
    'center_id': centerId,
  };

  Future<List<MapEntry<String, MultipartFile>>> imageFiles() async => [
    for (final image in images)
      MapEntry('images[]', await multipartFile(image.path)),
  ];

  @override
  String toString() =>
      'AdRequest(name: $name, price: $price, categoryId: $categoryId, '
      'subCategoryId: $subCategoryId, cityId: $cityId, centerId: $centerId, '
      'images: ${images.length}, keptImages: ${keptImageUrls.length})';
}

/// How a new ad is paid for, when the subscription package doesn't
/// cover it.
class AdPayment {
  const AdPayment.wallet()
    : method = walletMethod,
      receiptPath = null,
      transferReference = null;

  const AdPayment.transfer({
    required this.method,
    required String this.receiptPath,
    this.transferReference,
  });

  static const String walletMethod = 'wallet';

  /// 'wallet' or the code of a transfer method.
  final String method;

  /// Transfer receipt; required for every method except the wallet.
  final String? receiptPath;

  /// Optional transfer reference number.
  final String? transferReference;

  Map<String, dynamic> toFields() => {
    'payment_method': method,
    if (transferReference != null && transferReference!.trim().isNotEmpty)
      'transfer_reference': transferReference!.trim(),
  };

  Future<List<MapEntry<String, MultipartFile>>> files() async => [
    if (receiptPath != null && receiptPath!.isNotEmpty)
      MapEntry('receipt', await multipartFile(receiptPath!)),
  ];

  @override
  String toString() =>
      'AdPayment(method: $method, hasReceipt: ${receiptPath != null})';
}

Future<MultipartFile> multipartFile(String path) =>
    MultipartFile.fromFile(path, filename: path.split(RegExp(r'[/\\]')).last);
