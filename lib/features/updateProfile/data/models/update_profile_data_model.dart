import 'package:by3ly/core/general_models/json_value.dart';

// Tolerant parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before it
// reaches a typed field.
class UpdateProfileDataModel {
  bool? status;
  String? message;
  Data? data;

  UpdateProfileDataModel({this.status, this.message, this.data});

  UpdateProfileDataModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    final map = raw == null ? null : jsonMap(raw);
    data = map == null ? null : Data.fromJson(map);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["status"] = status;
    jsonData["message"] = message;
    if (data != null) {
      jsonData["data"] = data?.toJson();
    }
    return jsonData;
  }
}

class Data {
  User? user;

  Data({this.user});

  Data.fromJson(Map<String, dynamic> json) {
    final rawUser = json["user"];
    final map = rawUser == null ? null : jsonMap(rawUser);
    user = map == null ? null : User.fromJson(map);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (user != null) {
      jsonData["user"] = user?.toJson();
    }
    return jsonData;
  }
}

class User {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? image;
  String? token;
  int? centerId;
  int? cityId;
  String? cityName;
  String? centerName;
  String? createdAt;

  User({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.image,
    this.token,
    this.centerId,
    this.cityId,
    this.cityName,
    this.centerName,
    this.createdAt,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    name = jsonString(json["name"]);
    email = jsonString(json["email"]);
    phone = jsonString(json["phone"]);
    image = jsonString(json["image"]);
    token = jsonString(json["token"]);
    centerId = jsonInt(json["center_id"]);
    cityId = jsonInt(json["city_id"]);
    cityName = jsonString(json["cityName"]);
    centerName = jsonString(json["centerName"]);
    createdAt = jsonString(json["created_at"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    jsonData["email"] = email;
    jsonData["phone"] = phone;
    jsonData["image"] = image;
    jsonData["token"] = token;
    jsonData["center_id"] = centerId;
    jsonData["city_id"] = cityId;
    jsonData["cityName"] = cityName;
    jsonData["centerName"] = centerName;
    jsonData["created_at"] = createdAt;
    return jsonData;
  }
}
