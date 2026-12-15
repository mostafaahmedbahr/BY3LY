/// API envelope for the favourites list. Tolerant of the usual Laravel
/// variants (`status: true|1|"1"`, numeric strings, missing `data`).
class FavDataModel {
  const FavDataModel({this.status, this.message, this.data});

  factory FavDataModel.fromJson(Map<String, dynamic> json) => FavDataModel(
    status: _asBool(json['status']) ?? false,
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
    id: _asInt(json['id']),
    uniqueNumber: json['unique_number']?.toString(),
    name: json['name']?.toString(),
    desc: json['desc']?.toString(),
    price: json['price']?.toString(),
    image: json['image']?.toString(),
    images: _parseImages(json['images']),
    rate: _asInt(json['rate']),
    sellerRate: _asInt(json['seller_rate']),
    countCommenets: _asInt(json['countCommenets']),
    commenets: switch (json['commenets']) {
      final List list => list.toList(),
      _ => null,
    },
    // Everything on the favourites endpoint is a favourite by definition.
    isFavourite: _asBool(json['isFavourite']) ?? true,
    model: json['model']?.toString(),
    marka: json['marka']?.toString(),
    type: json['type']?.toString(),
    view: _asInt(json['view']),
    sellerId: _asInt(json['seller_id']),
    sellerName: json['seller_name']?.toString(),
    sellerImage: json['seller_image']?.toString(),
    sellerPhone: json['seller_phone']?.toString(),
    lat: json['lat']?.toString(),
    long: json['long']?.toString(),
    status: _asInt(json['status']),
    negotiable: _asInt(json['negotiable']),
    communication: _asInt(json['communication']),
    address: json['address']?.toString(),
    createdAt: json['created_at']?.toString(),
    isUrgent: _asBool(json['is_urgent']),
    views: _asInt(json['views']),
  );

  final int? id;
  final String? uniqueNumber;
  final String? name;
  final String? desc;
  final String? price;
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
      Images(id: _asInt(json['id']), image: json['image']?.toString());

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

int? _asInt(Object? v) => switch (v) {
  int() => v,
  num() => v.toInt(),
  bool() => v ? 1 : 0,
  String() => int.tryParse(v.trim()),
  _ => null,
};

bool? _asBool(Object? v) => switch (v) {
  bool() => v,
  num() => v != 0,
  String() => switch (v.toLowerCase().trim()) {
    'true' || '1' => true,
    'false' || '0' => false,
    _ => null,
  },
  _ => null,
};
