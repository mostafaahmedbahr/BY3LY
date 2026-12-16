import 'package:by3ly/core/general_models/json_value.dart';

/// Payment methods envelope: `{ status, message, data: { methods: [...] } }`.
class PaymentMethodsModel {
  bool? status;
  String? message;
  PaymentMethodsData? data;

  PaymentMethodsModel({this.status, this.message, this.data});

  PaymentMethodsModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = json['data'];
    data = raw is Map
        ? PaymentMethodsData.fromJson(Map<String, dynamic>.from(raw))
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

class PaymentMethodsData {
  List<PaymentMethod>? methods;

  PaymentMethodsData({this.methods});

  PaymentMethodsData.fromJson(Map<String, dynamic> json) {
    final raw = json['methods'];
    methods = raw is List
        ? raw
              .whereType<Map>()
              .map(
                (item) =>
                    PaymentMethod.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (methods != null) {
      jsonData['methods'] = methods?.map((item) => item.toJson()).toList();
    }
    return jsonData;
  }
}

/// A transfer method: [code] is what checkout posts, [account] is the
/// number / handle the user transfers to.
class PaymentMethod {
  String? code;
  String? name;
  String? account;

  PaymentMethod({this.code, this.name, this.account});

  PaymentMethod.fromJson(Map<String, dynamic> json) {
    code = jsonString(json['code']);
    name = jsonString(json['name']);
    account = jsonString(json['account']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['code'] = code;
    jsonData['name'] = name;
    jsonData['account'] = account;
    return jsonData;
  }
}
