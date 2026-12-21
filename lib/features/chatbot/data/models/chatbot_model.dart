import 'package:by3ly/core/general_models/json_value.dart';

/// `GET chatbot`: the signed url of the assistant page.
class ChatbotModel {
  const ChatbotModel({this.status, this.message, this.url});

  factory ChatbotModel.fromJson(Map<String, dynamic> json) => ChatbotModel(
    status: jsonBool(json['status']),
    message: jsonString(json['message']),
    url: jsonString(jsonMap(json['data'])?['url']),
  );

  final bool? status;
  final String? message;

  /// Valid for 12 hours and tied to the account: open it whole, with its
  /// `expires` and `signature`, and never log it.
  final String? url;
}
