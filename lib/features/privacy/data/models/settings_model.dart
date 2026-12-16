import 'package:by3ly/core/general_models/json_value.dart';

// Safe parsing helpers: the API sends flags as bool, int or String
// depending on the endpoint, so every scalar is normalised before it
// reaches a typed field.
/// `GET` / `PATCH settings` envelope. The settings sit at `data.settings`.
class SettingsModel {
  bool? status;
  String? message;
  SettingsData? data;

  SettingsModel({this.status, this.message, this.data});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    status = jsonBool(json['status']);
    message = jsonString(json['message']);
    final raw = jsonMap(json['data']);
    data = raw == null ? null : SettingsData.fromJson(raw);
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

class SettingsData {
  Settings? settings;

  SettingsData({this.settings});

  SettingsData.fromJson(Map<String, dynamic> json) {
    final raw = jsonMap(json['settings']);
    settings = raw == null ? null : Settings.fromJson(raw);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    if (settings != null) {
      jsonData['settings'] = settings?.toJson();
    }
    return jsonData;
  }
}

/// How buyers may reach the user, plus the store identity and the
/// new-products notification flag.
class Settings {
  /// The selected value among [contactMethods].
  String? contactMethod;

  /// The methods the backend offers, in display order.
  List<ContactMethod>? contactMethods;
  bool? canChat;
  bool? canCall;
  String? contactPhone;
  String? storeName;
  String? storeAddress;
  bool? notifyNewProducts;

  Settings({
    this.contactMethod,
    this.contactMethods,
    this.canChat,
    this.canCall,
    this.contactPhone,
    this.storeName,
    this.storeAddress,
    this.notifyNewProducts,
  });

  Settings.fromJson(Map<String, dynamic> json) {
    contactMethod = jsonString(json['contact_method']);
    contactMethods = jsonList(json['contact_methods'], ContactMethod.fromJson);
    canChat = jsonBool(json['can_chat']);
    canCall = jsonBool(json['can_call']);
    contactPhone = jsonString(json['contact_phone']);
    storeName = jsonString(json['store_name']);
    storeAddress = jsonString(json['store_address']);
    notifyNewProducts = jsonBool(json['notify_new_products']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['contact_method'] = contactMethod;
    if (contactMethods != null) {
      jsonData['contact_methods'] = contactMethods
          ?.map((method) => method.toJson())
          .toList();
    }
    jsonData['can_chat'] = canChat;
    jsonData['can_call'] = canCall;
    jsonData['contact_phone'] = contactPhone;
    jsonData['store_name'] = storeName;
    jsonData['store_address'] = storeAddress;
    jsonData['notify_new_products'] = notifyNewProducts;
    return jsonData;
  }
}

extension SettingsX on Settings {
  /// The backend's label for the contact method [value], if it sent one.
  String? labelOf(String value) {
    for (final method in contactMethods ?? const <ContactMethod>[]) {
      final label = method.label?.trim() ?? '';
      if (method.value == value && label.isNotEmpty) return label;
    }
    return null;
  }

  bool get hasStoreIdentity =>
      (storeName?.trim().isNotEmpty ?? false) ||
      (storeAddress?.trim().isNotEmpty ?? false);
}

class ContactMethod {
  String? value;
  String? label;

  ContactMethod({this.value, this.label});

  ContactMethod.fromJson(Map<String, dynamic> json) {
    value = jsonString(json['value']);
    label = jsonString(json['label']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['value'] = value;
    jsonData['label'] = label;
    return jsonData;
  }
}
