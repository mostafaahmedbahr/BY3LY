import 'package:by3ly/core/general_models/json_value.dart';

// Tolerant parsing: the API sends the same field as int, String, bool or
// null depending on the endpoint, so every value is normalised.
class ReportModel {
  bool? status;
  String? message;
  Data? data;

  ReportModel({this.status, this.message, this.data});

  ReportModel.fromJson(Map<String, dynamic> json) {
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
  List<Reasons>? reasons;

  Data({this.reasons});

  Data.fromJson(Map<String, dynamic> json) {
    reasons = jsonList(json["reasons"], Reasons.fromJson);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (reasons != null) {
      jsonData["reasons"] = reasons?.map((e) => e.toJson()).toList();
    }
    return jsonData;
  }
}

class Reasons {
  String? id;
  String? name;

  Reasons({this.id, this.name});

  Reasons.fromJson(Map<String, dynamic> json) {
    id = jsonString(json["id"]);
    name = jsonString(json["name"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["name"] = name;
    return jsonData;
  }
}
