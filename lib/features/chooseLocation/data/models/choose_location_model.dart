import 'location_json.dart';

/// Response of `addLocation` (saving the user's governorate and center).
class ChooseLocationModel {
  const ChooseLocationModel({this.status, this.number, this.message});

  factory ChooseLocationModel.fromJson(Map<String, dynamic> json) =>
      ChooseLocationModel(
        status: readBool(json['status']),
        number: readInt(json['number']),
        message: readString(json['message']),
      );

  final bool? status;
  final int? number;
  final String? message;

  bool get isSuccess => status == true;

  Map<String, dynamic> toJson() => {
    'status': status,
    'number': number,
    'message': message,
  };
}
