import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
class RegisterModel {
  bool? status;
  String? message;
  Data? data;

  RegisterModel({this.status, this.message, this.data});

  RegisterModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    data = raw is Map ? Data.fromJson(Map<String, dynamic>.from(raw)) : null;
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
  bool? isActive;
  String? code;
  // New API (activation flow) fields
  String? email;
  bool? requiresOtp;
  String? otp;
  String? nextStep;
  String? purpose;
  int? expiresIn;

  Data({
    this.user,
    this.isActive,
    this.code,
    this.email,
    this.requiresOtp,
    this.otp,
    this.nextStep,
    this.purpose,
    this.expiresIn,
  });

  Data.fromJson(Map<String, dynamic> json) {
    final rawUser = json["user"];
    user = rawUser is Map
        ? User.fromJson(Map<String, dynamic>.from(rawUser))
        : null;
    isActive = jsonBool(json["isActive"]);
    code = jsonString(json["code"]);
    email = jsonString(json["email"]) ?? user?.email;
    requiresOtp = jsonBool(json["requires_otp"]);
    otp = jsonString(json["otp"]);
    nextStep = jsonString(json["next_step"]);
    purpose = jsonString(json["purpose"]);
    expiresIn = jsonInt(json["expires_in"]);
  }

  /// Returns the OTP/code whatever key the backend used.
  String? get activationCode => otp ?? code;

  /// Returns the email whatever shape the backend used.
  String? get resolvedEmail => email ?? user?.email;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (user != null) {
      jsonData["user"] = user?.toJson();
    }
    jsonData["isActive"] = isActive;
    jsonData["code"] = code;
    jsonData["email"] = email;
    jsonData["requires_otp"] = requiresOtp;
    jsonData["otp"] = otp;
    jsonData["next_step"] = nextStep;
    jsonData["purpose"] = purpose;
    jsonData["expires_in"] = expiresIn;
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
