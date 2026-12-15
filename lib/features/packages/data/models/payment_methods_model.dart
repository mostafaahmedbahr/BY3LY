bool? _asBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

String? _asString(dynamic value) => value?.toString();

/// Payment methods envelope: `{ status, message, data: { methods: [...] } }`.
class PaymentMethodsModel {
  bool? status;
  String? message;
  PaymentMethodsData? data;

  PaymentMethodsModel({this.status, this.message, this.data});

  PaymentMethodsModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json['status']);
    message = _asString(json['message']);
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
    code = _asString(json['code']);
    name = _asString(json['name']);
    account = _asString(json['account']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['code'] = code;
    jsonData['name'] = name;
    jsonData['account'] = account;
    return jsonData;
  }
}
