import 'dart:io';

import 'package:by3ly/features/addAdvertisements/data/models/ad_request.dart';
import 'package:dio/dio.dart';

/// The fields of a new "wanted" request, sent as multipart form data.
class WantedRequest {
  const WantedRequest({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.subCategoryId,
    required this.cityId,
    required this.centerId,
    this.images = const [],
  });

  final String name;
  final String description;
  final int categoryId;
  final int subCategoryId;
  final int cityId;
  final int centerId;

  /// Optional, up to 10.
  final List<File> images;

  Map<String, dynamic> toFields() => {
    'name': name,
    'description': description,
    'category_id': categoryId,
    'sub_category_id': subCategoryId,
    'city_id': cityId,
    'center_id': centerId,
  };

  Future<List<MapEntry<String, MultipartFile>>> imageFiles() async => [
    for (final image in images)
      MapEntry('images[]', await multipartFile(image.path)),
  ];
}
