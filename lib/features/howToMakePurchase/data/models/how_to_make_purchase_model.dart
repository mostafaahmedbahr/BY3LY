import 'package:by3ly/core/general_models/json_value.dart';

// The purchase-instructions endpoint is loosely typed on the server: `status`
// can arrive as a bool, 0/1 or a string, and `data` is not always a map. The
// readers below keep a malformed payload from crashing the screen.

/// Response envelope of the purchase-instructions endpoint.
class HowToMakePurchaseModel {
  const HowToMakePurchaseModel({this.status, this.message, this.data});

  factory HowToMakePurchaseModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return HowToMakePurchaseModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      data: raw is Map
          ? PurchaseInstructions.fromJson(Map<String, dynamic>.from(raw))
          : null,
    );
  }

  final bool? status;
  final String? message;
  final PurchaseInstructions? data;
}

/// The server-rendered purchase instructions page.
class PurchaseInstructions {
  const PurchaseInstructions({
    this.id,
    this.title,
    this.html,
    this.language,
    this.direction,
    this.updatedAt,
  });

  factory PurchaseInstructions.fromJson(Map<String, dynamic> json) =>
      PurchaseInstructions(
        id: jsonInt(json['id']),
        title: jsonString(json['title']),
        html: jsonString(json['html']),
        language: jsonString(json['language']),
        direction: jsonString(json['direction']),
        updatedAt: jsonString(json['updated_at']),
      );

  final int? id;
  final String? title;
  final String? html;
  final String? language;
  final String? direction;
  final String? updatedAt;

  /// The page is Arabic-first, so anything but an explicit `ltr` is RTL.
  bool get isRtl => (direction ?? 'rtl') != 'ltr';
}
