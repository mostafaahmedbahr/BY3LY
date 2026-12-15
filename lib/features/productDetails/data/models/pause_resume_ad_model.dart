bool? _asBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

String? _asString(dynamic value) => value?.toString();

/// `POST pauseAd` / `POST resumeAd` envelope.
class PauseResumeAdModel {
  bool? status;
  String? message;
  PauseResumeAdData? data;

  PauseResumeAdModel({this.status, this.message, this.data});

  PauseResumeAdModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json['status']);
    message = _asString(json['message']);
    final raw = json['data'];
    data = raw is Map
        ? PauseResumeAdData.fromJson(Map<String, dynamic>.from(raw))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['status'] = status;
    jsonData['message'] = message;
    if (data != null) {
      jsonData['data'] = data?.toJson();
    }
    return jsonData;
  }
}

/// The ad's state after the change.
class PauseResumeAdData {
  int? adId;
  bool? isPaused;
  int? status;

  PauseResumeAdData({this.adId, this.isPaused, this.status});

  PauseResumeAdData.fromJson(Map<String, dynamic> json) {
    adId = _asInt(json['ad_id']);
    isPaused = _asBool(json['is_paused']);
    status = _asInt(json['status']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['ad_id'] = adId;
    jsonData['is_paused'] = isPaused;
    jsonData['status'] = status;
    return jsonData;
  }
}
