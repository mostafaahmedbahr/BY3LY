class AppVersionModel {
  final bool status;
  final String message;
  final VersionData data;

  AppVersionModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory AppVersionModel.fromJson(Map<String, dynamic> json) {
    return AppVersionModel(
      status: _parseBool(json['status']),
      message: json['message']?.toString() ?? '',
      // Laravel sends an empty list instead of an empty object.
      data: VersionData.fromJson(
        json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : const {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message, 'data': data.toJson()};
  }
}

class VersionData {
  final String version;
  final String android;
  final String ios;
  final String updateMessage;

  VersionData({
    required this.version,
    required this.android,
    required this.ios,
    required this.updateMessage,
  });

  factory VersionData.fromJson(Map<String, dynamic> json) {
    return VersionData(
      version: json['version']?.toString() ?? '',
      android: json['android']?.toString() ?? '',
      ios: json['ios']?.toString() ?? '',
      updateMessage: json['update_message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'android': android,
      'ios': ios,
      'update_message': updateMessage,
    };
  }
}

/// The backend sends `status` as a bool, `1`/`0` or `"true"`/`"1"`.
bool _parseBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return false;
}
