import 'package:by3ly/core/general_models/json_value.dart';

/// Change password API response. Tolerant parsing — the backend may send
/// `status` as bool or 0/1, `number` as num or string.
class ChangePasswordModel {
  bool? status;
  int? number;
  String? message;

  ChangePasswordModel({this.message, this.status, this.number});

  ChangePasswordModel.fromJson(Map<String, dynamic> json) {
    message = json["message"]?.toString();
    number = jsonInt(json["number"]);
    status = jsonBool(json["status"]);
  }

  Map<String, dynamic> toJson() {
    final jsonData = <String, dynamic>{};
    jsonData["message"] = message;
    jsonData["status"] = status;
    jsonData["number"] = number;
    return jsonData;
  }
}
