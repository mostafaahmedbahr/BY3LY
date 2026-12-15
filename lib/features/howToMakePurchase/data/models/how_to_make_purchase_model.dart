// The purchase-instructions endpoint is loosely typed on the server: `status`
// can arrive as a bool, 0/1 or a string, and `data` is not always a map. The
// readers below keep a malformed payload from crashing the screen.

String? _string(dynamic v) => v?.toString();

int? _int(dynamic v) => switch (v) {
  int() => v,
  double() => v.toInt(),
  String() => int.tryParse(v.trim()),
  bool() => v ? 1 : 0,
  _ => null,
};

bool? _bool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    return switch (v.trim().toLowerCase()) {
      'true' || '1' => true,
      'false' || '0' => false,
      _ => null,
    };
  }
  return null;
}

/// Response envelope of the purchase-instructions endpoint.
class HowToMakePurchaseModel {
  const HowToMakePurchaseModel({this.status, this.message, this.data});

  factory HowToMakePurchaseModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return HowToMakePurchaseModel(
      status: _bool(json['status']),
      message: _string(json['message']),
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
        id: _int(json['id']),
        title: _string(json['title']),
        html: _string(json['html']),
        language: _string(json['language']),
        direction: _string(json['direction']),
        updatedAt: _string(json['updated_at']),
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
