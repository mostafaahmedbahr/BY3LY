import 'package:by3ly/core/general_models/json_value.dart';

// Tolerant parsing: the API sends the same field as int, String, bool or
// null depending on the endpoint, so every value is normalised before it
// reaches a typed field.
class ReportProductComplaintsTypesModel {
  bool? status;
  String? message;
  Data? data;

  ReportProductComplaintsTypesModel({this.status, this.message, this.data});

  ReportProductComplaintsTypesModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json["status"]);
    message = jsonString(json["message"]);
    final raw = json["data"];
    data = raw is Map ? Data.fromJson(Map<String, dynamic>.from(raw)) : null;
  }

  static List<ReportProductComplaintsTypesModel> fromList(
    List<Map<String, dynamic>> list,
  ) {
    return list.map(ReportProductComplaintsTypesModel.fromJson).toList();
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

  ReportProductComplaintsTypesModel copyWith({
    bool? status,
    String? message,
    Data? data,
  }) => ReportProductComplaintsTypesModel(
    status: status ?? this.status,
    message: message ?? this.message,
    data: data ?? this.data,
  );
}

class Data {
  List<Complaints>? complaints;

  Data({this.complaints});

  Data.fromJson(Map<String, dynamic> json) {
    complaints = jsonList(json["complaints"], Complaints.fromJson);
  }

  static List<Data> fromList(List<Map<String, dynamic>> list) {
    return list.map(Data.fromJson).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (complaints != null) {
      jsonData["complaints"] = complaints?.map((e) => e.toJson()).toList();
    }
    return jsonData;
  }

  Data copyWith({List<Complaints>? complaints}) =>
      Data(complaints: complaints ?? this.complaints);
}

class Complaints {
  int? id;
  String? text;

  Complaints({this.id, this.text});

  Complaints.fromJson(Map<String, dynamic> json) {
    id = jsonInt(json["id"]);
    text = jsonString(json["text"]);
  }

  static List<Complaints> fromList(List<Map<String, dynamic>> list) {
    return list.map(Complaints.fromJson).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData["id"] = id;
    jsonData["text"] = text;
    return jsonData;
  }

  Complaints copyWith({int? id, String? text}) =>
      Complaints(id: id ?? this.id, text: text ?? this.text);
}
