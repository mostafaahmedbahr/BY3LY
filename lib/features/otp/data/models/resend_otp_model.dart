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

/// Resend envelope: `{ status, message, data: { phone, code } }`.
class ResendOtpModel {
  bool? status;
  String? message;
  ResendOtpData? data;

  ResendOtpModel({this.status, this.message, this.data});

  ResendOtpModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json["status"]);
    message = _asString(json["message"]);
    final raw = json["data"];
    data = raw is Map
        ? ResendOtpData.fromJson(Map<String, dynamic>.from(raw))
        : null;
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

class ResendOtpData {
  String? phone;
  int? code;

  ResendOtpData({this.phone, this.code});

  ResendOtpData.fromJson(Map<String, dynamic> json) {
    phone = _asString(json["phone"]);
    code = _asInt(json["code"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["phone"] = phone;
    jsonData["code"] = code;
    return jsonData;
  }
}
