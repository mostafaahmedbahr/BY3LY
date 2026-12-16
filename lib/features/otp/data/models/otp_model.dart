import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
/// A string that is missing, blank or the literal `"null"` counts as absent.
String? _nonBlank(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty || text == 'null') return null;
  return text;
}

/// Verify envelope: `{ status, message, data: { user, isActive, token?, ... } }`.
class OtpModel {
  bool? status;
  String? message;
  OtpData? data;

  OtpModel({this.status, this.message, this.data});

  OtpModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    data = raw is Map ? OtpData.fromJson(Map<String, dynamic>.from(raw)) : null;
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

class OtpData {
  User? user;
  bool? isActive;
  String? code;
  // The backend may also return token/email at the data level.
  String? email;
  String? token;
  bool? requiresOtp;
  String? otp;
  String? nextStep;

  OtpData({
    this.user,
    this.isActive,
    this.code,
    this.email,
    this.token,
    this.requiresOtp,
    this.otp,
    this.nextStep,
  });

  OtpData.fromJson(Map<String, dynamic> json) {
    final rawUser = json["user"];
    user = rawUser is Map
        ? User.fromJson(Map<String, dynamic>.from(rawUser))
        : null;
    isActive = jsonBool(json["isActive"]) ?? jsonBool(json["is_active"]);
    code = jsonString(json["code"] ?? json["otp"]);
    email = jsonString(json["email"]);
    token = jsonString(json["token"]) ?? jsonString(json["access_token"]);
    requiresOtp = jsonBool(json["requires_otp"]);
    otp = jsonString(json["otp"]);
    nextStep = jsonString(json["next_step"]);
  }

  /// The token whichever shape the backend used; null when there is none.
  String? get resolvedToken => _nonBlank(token) ?? _nonBlank(user?.token);

  /// The email whichever shape the backend used; null when there is none.
  String? get resolvedEmail => _nonBlank(email) ?? _nonBlank(user?.email);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (user != null) {
      jsonData["user"] = user?.toJson();
    }
    jsonData["isActive"] = isActive;
    jsonData["code"] = code;
    jsonData["email"] = email;
    jsonData["token"] = token;
    jsonData["requires_otp"] = requiresOtp;
    jsonData["otp"] = otp;
    jsonData["next_step"] = nextStep;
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
    token = jsonString(json["token"]) ?? jsonString(json["access_token"]);
    centerId = jsonInt(json["center_id"]);
    cityId = jsonInt(json["city_id"]);
    cityName = jsonString(json["cityName"]) ?? jsonString(json["city_name"]);
    centerName =
        jsonString(json["centerName"]) ?? jsonString(json["center_name"]);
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
