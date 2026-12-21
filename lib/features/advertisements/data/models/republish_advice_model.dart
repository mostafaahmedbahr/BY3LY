import 'package:by3ly/core/general_models/json_value.dart';

/// `GET adRepublishAdvice`: tips shown before republishing or resuming an ad.
/// Reading it costs nothing and does not change the ad.
class RepublishAdviceModel {
  const RepublishAdviceModel({this.status, this.message, this.data});

  factory RepublishAdviceModel.fromJson(Map<String, dynamic> json) {
    final data = jsonMap(json['data']);
    return RepublishAdviceModel(
      status: jsonBool(json['status']),
      message: jsonString(json['message']),
      data: data == null ? null : RepublishAdvice.fromJson(data),
    );
  }

  final bool? status;
  final String? message;
  final RepublishAdvice? data;
}

class RepublishAdvice {
  const RepublishAdvice({
    this.shouldShow = false,
    this.headline,
    this.comparison,
    this.tips = const [],
    this.canEdit = true,
    this.canContinue = true,
    this.continueEndpoint,
  });

  factory RepublishAdvice.fromJson(Map<String, dynamic> json) {
    final comparison = jsonMap(json['comparison']);
    final actions = jsonMap(json['actions']);
    return RepublishAdvice(
      shouldShow: jsonBool(json['should_show']) ?? false,
      headline: jsonString(json['headline']),
      // The market numbers are null when the sample is too small.
      comparison: jsonBool(comparison?['available']) == true
          ? AdComparison.fromJson(comparison!)
          : null,
      tips: jsonList(json['tips'], RepublishTip.fromJson) ?? const [],
      canEdit: jsonBool(actions?['can_edit']) ?? true,
      canContinue: jsonBool(actions?['can_continue']) ?? true,
      continueEndpoint: jsonString(actions?['continue_endpoint']),
    );
  }

  final bool shouldShow;
  final String? headline;

  /// Null when there are not enough similar ads to compare with.
  final AdComparison? comparison;
  final List<RepublishTip> tips;
  final bool canEdit;
  final bool canContinue;

  /// `republishAd` or `resumeAd`.
  final String? continueEndpoint;
}

/// The ad's views next to those of similar ads.
class AdComparison {
  const AdComparison({
    this.scopeName,
    this.yourViews,
    this.medianViews,
    this.topViews,
  });

  factory AdComparison.fromJson(Map<String, dynamic> json) => AdComparison(
    scopeName: jsonString(json['scope_name']),
    yourViews: jsonInt(json['your_views']),
    medianViews: jsonInt(json['peer_median_views']),
    topViews: jsonInt(json['peer_top_views']),
  );

  /// Name of the category compared with.
  final String? scopeName;
  final int? yourViews;
  final int? medianViews;
  final int? topViews;
}

class RepublishTip {
  const RepublishTip({this.code, this.title, this.body, this.action});

  factory RepublishTip.fromJson(Map<String, dynamic> json) => RepublishTip(
    code: jsonString(json['code']),
    title: jsonString(json['title']),
    body: jsonString(json['body']),
    action: jsonString(json['action']),
  );

  /// views_low, price_high, few_images, short_description or low_saves.
  final String? code;
  final String? title;
  final String? body;

  /// What to edit: edit_ad, edit_price, edit_images or edit_description.
  final String? action;
}
