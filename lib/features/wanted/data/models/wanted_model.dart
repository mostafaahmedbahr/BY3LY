import 'package:by3ly/core/general_models/json_value.dart';
import 'package:by3ly/features/home/data/models/home_model.dart';

/// `GET wanted` / `GET getMyWanted`: one page of requests.
class WantedListModel {
  const WantedListModel({
    this.status,
    this.message,
    this.wanted = const [],
    this.totalPages,
  });

  factory WantedListModel.fromJson(Map<String, dynamic> json) {
    final data = jsonMap(json['data']);
    return WantedListModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      wanted: jsonList(data?['wanted'], WantedModel.fromJson) ?? const [],
      totalPages: jsonInt(jsonMap(data?['pagination'])?['total_pages']),
    );
  }

  final bool? status;
  final String? message;
  final List<WantedModel> wanted;
  final int? totalPages;
}

/// `GET wantedDetails`. A missing request answers 200 with `status: false`.
class WantedDetailsModel {
  const WantedDetailsModel({this.status, this.message, this.wanted});

  factory WantedDetailsModel.fromJson(Map<String, dynamic> json) {
    final wanted = jsonMap(jsonMap(json['data'])?['wanted']);
    return WantedDetailsModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      wanted: wanted == null ? null : WantedModel.fromJson(wanted),
    );
  }

  final bool? status;
  final String? message;
  final WantedModel? wanted;
}

/// A "ناقصني" request: something a customer is looking for. It has no price,
/// discount or sale state.
class WantedModel {
  const WantedModel({
    this.id,
    this.name,
    this.description,
    this.category,
    this.subCategory,
    this.city,
    this.center,
    this.image,
    this.images = const [],
    this.requester,
    this.date,
  });

  factory WantedModel.fromJson(Map<String, dynamic> json) {
    final requester = jsonMap(json['requester']);
    return WantedModel(
      id: jsonInt(json['id']),
      name: jsonString(json['name']),
      description: jsonString(json['description']) ?? jsonString(json['desc']),
      category: jsonString(json['category']),
      subCategory: jsonString(json['sub_category']),
      city: jsonString(json['city']),
      center: jsonString(json['center']),
      image: jsonString(json['image']),
      images: jsonList(json['images'], ProductImage.fromJson) ?? const [],
      requester: requester == null ? null : ProductSeller.fromJson(requester),
      date: jsonString(json['date']) ?? jsonString(json['created_at']),
    );
  }

  final int? id;
  final String? name;
  final String? description;
  final String? category;
  final String? subCategory;
  final String? city;
  final String? center;

  /// Cover image; the backend sends a default one when there are no photos.
  final String? image;
  final List<ProductImage> images;

  /// Same shape as the seller of an ad.
  final ProductSeller? requester;
  final String? date;

  /// "القاهرة - مدينة نصر", skipping the empty parts.
  String get location => _join([city, center], ' - ');

  /// "عربيات  •  ملاكي", skipping the empty parts.
  String get categoryLabel => _join([category, subCategory], '  •  ');

  /// The day only: the API may send a full ISO timestamp.
  String get day => (date ?? '').split('T').first;

  /// Image URLs for the gallery, falling back to the cover [image].
  List<String> get galleryUrls {
    final urls = [
      for (final img in images)
        if (img.image?.trim() case final url? when url.isNotEmpty) url,
    ];
    final cover = image?.trim() ?? '';
    if (urls.isEmpty && cover.isNotEmpty) urls.add(cover);
    return urls;
  }

  static String _join(List<String?> parts, String separator) =>
      parts.where((p) => p?.trim().isNotEmpty ?? false).join(separator);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'sub_category': subCategory,
    'city': city,
    'center': center,
    'image': image,
    'images': [for (final img in images) img.toJson()],
    if (requester != null) 'requester': requester!.toJson(),
    'date': date,
  };
}
