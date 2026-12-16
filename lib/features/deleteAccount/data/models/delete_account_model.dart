import 'package:by3ly/core/general_models/json_value.dart';

/// API envelope for the delete-account request. Tolerant of the usual
/// Laravel variants (`status: true|1|"1"`, numeric `number`, missing `message`).
class DeleteAccountModel {
  const DeleteAccountModel({this.status, this.number, this.message});

  factory DeleteAccountModel.fromJson(Map<String, dynamic> json) =>
      DeleteAccountModel(
        status: jsonBool(json['status']),
        number: jsonInt(json['number']),
        message: json['message']?.toString(),
      );

  final bool? status;
  final int? number;
  final String? message;

  /// The server's message, or null when it sent none (or only whitespace).
  String? get serverMessage {
    final text = message?.trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'number': number,
    'message': message,
  };
}
