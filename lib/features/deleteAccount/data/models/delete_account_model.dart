/// API envelope for the delete-account request. Tolerant of the usual
/// Laravel variants (`status: true|1|"1"`, numeric `number`, missing `message`).
class DeleteAccountModel {
  const DeleteAccountModel({this.status, this.number, this.message});

  factory DeleteAccountModel.fromJson(Map<String, dynamic> json) =>
      DeleteAccountModel(
        status: _asBool(json['status']),
        number: _asInt(json['number']),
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

int? _asInt(Object? v) => switch (v) {
  int() => v,
  num() => v.toInt(),
  bool() => v ? 1 : 0,
  String() => int.tryParse(v.trim()),
  _ => null,
};

bool? _asBool(Object? v) => switch (v) {
  bool() => v,
  num() => v != 0,
  String() => switch (v.toLowerCase().trim()) {
    'true' || '1' => true,
    'false' || '0' => false,
    _ => null,
  },
  _ => null,
};
