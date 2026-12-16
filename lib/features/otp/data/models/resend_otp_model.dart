import 'package:by3ly/core/general_models/json_value.dart';

/// Resend envelope: `{ status, message, data: { phone, code } }`.
class ResendOtpModel {
  bool? status;
  String? message;
  ResendOtpData? data;

  ResendOtpModel({this.status, this.message, this.data});

  ResendOtpModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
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
    phone = jsonString(json["phone"]);
    code = jsonInt(json["code"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["phone"] = phone;
    jsonData["code"] = code;
    return jsonData;
  }
}
