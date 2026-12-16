import 'package:by3ly/core/general_models/json_value.dart';

class BannersModel {
  bool? status;
  String? message;
  List<BannerItem>? banners;

  BannersModel({this.status, this.message, this.banners});

  BannersModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    // `data` is either the list itself or a map wrapping it.
    final rawData = json["data"];
    final rawList = rawData is Map
        ? rawData["banners"] ??
              rawData["data"] ??
              rawData["slides"] ??
              rawData["items"]
        : rawData;
    banners = rawList is List
        ? rawList.map(BannerItem.fromJson).toList()
        : <BannerItem>[];
  }
}

class BannerItem {
  int? id;
  String? image;
  String? title;
  String? description;
  String? link;

  BannerItem({this.id, this.image, this.title, this.description, this.link});

  /// Accepts a full object, a bare image-url string, or a map with
  /// assorted key namings. Unknown shapes become an empty item that
  /// the UI skips instead of crashing the whole list.
  factory BannerItem.fromJson(dynamic json) {
    if (json is String) {
      return BannerItem(image: json.trim().isEmpty ? null : json);
    }
    final map = jsonMap(json);
    if (map == null) return BannerItem();
    String? firstOf(List<String> keys) => keys
        .map((k) => jsonString(map[k]))
        .firstWhere((v) => v != null, orElse: () => null);
    return BannerItem(
      id: jsonInt(map["id"]),
      image: firstOf(["image", "image_url", "banner", "photo", "url"]),
      title: firstOf(["title", "name"]),
      description: firstOf(["description", "desc"]),
      link: firstOf(["link", "url", "action_url", "redirect"]),
    );
  }

  /// Whether the slider can show this banner at all.
  bool get hasImage => image?.trim().isNotEmpty ?? false;
}
