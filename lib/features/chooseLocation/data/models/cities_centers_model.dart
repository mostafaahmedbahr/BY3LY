import 'location_json.dart';

/// Response of `getCities`: every governorate with its centers.
class AllCitiesAndCentersModel {
  const AllCitiesAndCentersModel({
    this.status,
    this.message,
    this.cities = const [],
  });

  factory AllCitiesAndCentersModel.fromJson(Map<String, dynamic> json) {
    final data = readMap(json['data']);
    return AllCitiesAndCentersModel(
      status: readBool(json['status']),
      message: readString(json['message']),
      cities: readList(data?['cities'], CityModel.fromJson),
    );
  }

  final bool? status;
  final String? message;
  final List<CityModel> cities;

  bool get isSuccess => status == true;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': {'cities': cities.map((c) => c.toJson()).toList()},
  };
}

/// A governorate.
class CityModel {
  const CityModel({
    required this.id,
    required this.name,
    this.centers = const [],
  });

  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
    id: readInt(json['id']) ?? 0,
    name: readString(json['name']) ?? '',
    centers: readList(json['centers'], CenterModel.fromJson),
  );

  final int id;
  final String name;
  final List<CenterModel> centers;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'centers': centers.map((c) => c.toJson()).toList(),
  };
}

/// A center (district) inside a governorate.
class CenterModel {
  const CenterModel({required this.id, required this.name});

  factory CenterModel.fromJson(Map<String, dynamic> json) => CenterModel(
    id: readInt(json['id']) ?? 0,
    name: readString(json['name']) ?? '',
  );

  final int id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

extension CityListLookup on List<CityModel> {
  CityModel? byId(int? id) {
    if (id == null) return null;
    for (final city in this) {
      if (city.id == id) return city;
    }
    return null;
  }
}

extension CenterListLookup on List<CenterModel> {
  CenterModel? byId(int? id) {
    if (id == null) return null;
    for (final center in this) {
      if (center.id == id) return center;
    }
    return null;
  }
}
