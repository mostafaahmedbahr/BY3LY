import 'package:by3ly/core/general_models/json_value.dart';

// Tolerant parsing: the API sends the same field as int, String, bool or
// null depending on the endpoint, so every value is normalised.
class AddComplaintModel {
  bool? status;
  int? number;
  String? message;

  AddComplaintModel({this.status, this.number, this.message});

  AddComplaintModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    number = jsonInt(json["number"]);
    message = json["message"]?.toString();
  }

  static List<AddComplaintModel> fromList(List<Map<String, dynamic>> list) {
    return list.map(AddComplaintModel.fromJson).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["status"] = status;
    jsonData["number"] = number;
    jsonData["message"] = message;
    return jsonData;
  }

  AddComplaintModel copyWith({bool? status, int? number, String? message}) =>
      AddComplaintModel(
        status: status ?? this.status,
        number: number ?? this.number,
        message: message ?? this.message,
      );
}
