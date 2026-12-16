import 'package:by3ly/core/general_models/json_value.dart';

/// `POST pauseAd` / `POST resumeAd` envelope.
class PauseResumeAdModel {
  bool? status;
  String? message;
  PauseResumeAdData? data;

  PauseResumeAdModel({this.status, this.message, this.data});

  PauseResumeAdModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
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
    adId = jsonInt(json['ad_id']);
    isPaused = jsonBool(json['is_paused']);
    status = jsonInt(json['status']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['ad_id'] = adId;
    jsonData['is_paused'] = isPaused;
    jsonData['status'] = status;
    return jsonData;
  }
}
