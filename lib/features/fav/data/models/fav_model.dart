import 'package:by3ly/core/general_models/json_value.dart';

/// API envelope for the favourites list. Tolerant of the usual Laravel
/// variants (`status: true|1|"1"`, numeric strings, missing `data`).
class FavDataModel {
  const FavDataModel({this.status, this.message, this.data});

  factory FavDataModel.fromJson(Map<String, dynamic> json) => FavDataModel(
    status: jsonBool(json['status']) ?? false,
    message: json['message']?.toString(),
    data: switch (json['data']) {
      final Map<String, dynamic> data => Data.fromJson(data),
      _ => null,
    },
  );

  final bool? status;
  final String? message;
  final Data? data;

  /// The server's message, or null when it sent none (or only whitespace).
  String? get serverMessage => _nonBlank(message);

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class Data {
  const Data({this.favourites});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    favourites: switch (json['favourites']) {
      final List list =>
        list
            .whereType<Map<String, dynamic>>()
            .map(Favourites.fromJson)
            .toList(),
      _ => null,
    },
  );

  /// Kept growable: the cubit drops an item from it right after removal.
  final List<Favourites>? favourites;

  Map<String, dynamic> toJson() => {
    if (favourites != null)
      'favourites': favourites!.map((e) => e.toJson()).toList(),
  };
}

class Favourites {
  const Favourites({
    this.id,
    this.uniqueNumber,
    this.name,
    this.desc,
    this.price,
    this.discount,
    this.finalPrice,
    this.image,
    this.images,
    this.rate,
    this.sellerRate,
    this.countCommenets,
    this.commenets,
    this.isFavourite,
    this.model,
    this.marka,
    this.type,
    this.view,
    this.sellerId,
    this.sellerName,
    this.sellerImage,
    this.sellerPhone,
    this.lat,
    this.long,
    this.status,
    this.negotiable,
    this.communication,
    this.address,
    this.createdAt,
    this.isUrgent,
    this.views,
  });

  factory Favourites.fromJson(Map<String, dynamic> json) => Favourites(
    id: jsonInt(json['id']),
    uniqueNumber: json['unique_number']?.toString(),
    name: json['name']?.toString(),
    desc: json['desc']?.toString(),
    price: json['price']?.toString(),
    discount: jsonInt(json['discount']),
    finalPrice: jsonDouble(json['final_price']),
    image: json['image']?.toString(),
    images: _parseImages(json['images']),
    rate: jsonInt(json['rate']),
    sellerRate: jsonInt(json['seller_rate']),
    countCommenets: jsonInt(json['countCommenets']),
    commenets: switch (json['commenets']) {
      final List list => list.toList(),
      _ => null,
    },
    // Everything on the favourites endpoint is a favourite by definition.
    isFavourite: jsonBool(json['isFavourite']) ?? true,
    model: json['model']?.toString(),
    marka: json['marka']?.toString(),
    type: json['type']?.toString(),
    view: jsonInt(json['view']),
    sellerId: jsonInt(json['seller_id']),
    sellerName: json['seller_name']?.toString(),
    sellerImage: json['seller_image']?.toString(),
    sellerPhone: json['seller_phone']?.toString(),
    lat: json['lat']?.toString(),
    long: json['long']?.toString(),
    status: jsonInt(json['status']),
    negotiable: jsonInt(json['negotiable']),
    communication: jsonInt(json['communication']),
    address: json['address']?.toString(),
    createdAt: json['created_at']?.toString(),
    isUrgent: jsonBool(json['is_urgent']),
    views: jsonInt(json['views']),
  );

  final int? id;
  final String? uniqueNumber;
  final String? name;
  final String? desc;
  final String? price;

  /// Discount amount, not a percentage.
  final int? discount;
  final double? finalPrice;
  final String? image;
  final List<Images>? images;
  final int? rate;
  final int? sellerRate;
  final int? countCommenets;
  final List<dynamic>? commenets;
  final bool? isFavourite;
  final String? model;
  final String? marka;
  final String? type;
  final int? view;
  final int? sellerId;
  final String? sellerName;
  final String? sellerImage;
  final String? sellerPhone;
  final String? lat;
  final String? long;
  final int? status;
  final int? negotiable;
  final int? communication;
  final String? address;
  final String? createdAt;
  final bool? isUrgent;
  final int? views;

  /// Case-insensitive match on name or description, for the local search.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return (name ?? '').toLowerCase().contains(q) ||
        (desc ?? '').toLowerCase().contains(q);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'unique_number': uniqueNumber,
    'name': name,
    'desc': desc,
    'price': price,
    'discount': discount,
    'final_price': finalPrice,
    'image': image,
    if (images != null) 'images': images!.map((e) => e.toJson()).toList(),
    'rate': rate,
    'seller_rate': sellerRate,
    'countCommenets': countCommenets,
    if (commenets != null) 'commenets': commenets,
    'isFavourite': isFavourite,
    'model': model,
    'marka': marka,
    'type': type,
    'view': view,
    'seller_id': sellerId,
    'seller_name': sellerName,
    'seller_image': sellerImage,
    'seller_phone': sellerPhone,
    'lat': lat,
    'long': long,
    'status': status,
    'negotiable': negotiable,
    'communication': communication,
    'address': address,
    'created_at': createdAt,
    'is_urgent': isUrgent,
    'views': views,
  };
}

class Images {
  const Images({this.id, this.image});

  factory Images.fromJson(Map<String, dynamic> json) =>
      Images(id: jsonInt(json['id']), image: json['image']?.toString());

  final int? id;
  final String? image;

  Map<String, dynamic> toJson() => {'id': id, 'image': image};
}

/// The API sends images either as objects (`{id, image}`) or bare URLs.
List<Images>? _parseImages(Object? v) {
  if (v is! List) return null;
  return [
    for (final e in v)
      if (e is Map<String, dynamic>)
        Images.fromJson(e)
      else if (e is String && e.trim().isNotEmpty)
        Images(image: e.trim()),
  ];
}

String? _nonBlank(String? v) {
  final text = v?.trim();
  return (text == null || text.isEmpty) ? null : text;
}
