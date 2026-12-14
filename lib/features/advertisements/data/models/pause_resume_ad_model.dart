import 'package:by3ly/core/general_models/json_value.dart';

/// Response of `pauseAd` / `resumeAd`:
/// ```json
/// {"status": true, "message": "...", "data": {"ad_id": 1, "is_paused": true, "status": 1}}
/// ```
class PauseResumeAdModel {
  PauseResumeAdModel({this.status, this.message, this.data});

  PauseResumeAdModel.fromJson(Map<String, dynamic> json)
    : status = jsonBool(json['status']),
      message = jsonString(json['message']),
      data = switch (jsonMap(json['data'])) {
        final map? => PauseResumeAdData.fromJson(map),
        null => null,
      };

  final bool? status;
  final String? message;
  final PauseResumeAdData? data;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class PauseResumeAdData {
  PauseResumeAdData({this.adId, this.isPaused, this.status});

  PauseResumeAdData.fromJson(Map<String, dynamic> json)
    : adId = jsonInt(json['ad_id']),
      isPaused = jsonBool(json['is_paused']),
      status = jsonInt(json['status']);

  final int? adId;
  final bool? isPaused;
  final int? status;

  Map<String, dynamic> toJson() => {
    'ad_id': adId,
    'is_paused': isPaused,
    'status': status,
  };
}
