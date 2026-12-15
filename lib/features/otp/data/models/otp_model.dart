// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised before
// it reaches a typed field.
bool? _asBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  return int.tryParse(value.toString().trim());
}

String? _asString(dynamic value) => value?.toString();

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
    status = _asBool(json["status"]);
    message = _asString(json["message"]);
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
    isActive = _asBool(json["isActive"]) ?? _asBool(json["is_active"]);
    code = _asString(json["code"] ?? json["otp"]);
    email = _asString(json["email"]);
    token = _asString(json["token"]) ?? _asString(json["access_token"]);
    requiresOtp = _asBool(json["requires_otp"]);
    otp = _asString(json["otp"]);
    nextStep = _asString(json["next_step"]);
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
    id = _asInt(json["id"]);
    name = _asString(json["name"]);
    email = _asString(json["email"]);
    phone = _asString(json["phone"]);
    image = _asString(json["image"]);
    token = _asString(json["token"]) ?? _asString(json["access_token"]);
    centerId = _asInt(json["center_id"]);
    cityId = _asInt(json["city_id"]);
    cityName = _asString(json["cityName"]) ?? _asString(json["city_name"]);
    centerName =
        _asString(json["centerName"]) ?? _asString(json["center_name"]);
    createdAt = _asString(json["created_at"]);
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
