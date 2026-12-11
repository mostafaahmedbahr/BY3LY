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
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: VersionData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.toJson(),
    };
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
      version: json['version'] ?? '',
      android: json['android'] ?? '',
      ios: json['ios'] ?? '',
      updateMessage: json['update_message'] ?? '',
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
