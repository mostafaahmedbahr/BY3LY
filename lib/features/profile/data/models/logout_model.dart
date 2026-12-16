import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends the same field as int, String, bool
// or null depending on the endpoint, so every scalar is normalised.
class LogoutModel {
  bool? status;
  int? number;
  String? message;

  LogoutModel({this.status, this.number, this.message});

  LogoutModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    number = jsonInt(json['number']);
    message = json['message']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['number'] = number;
    data['message'] = message;
    return data;
  }
}
