// Safe parsing helpers: the API sends flags as bool, int or String
// depending on the endpoint, so every scalar is normalised before it
// reaches a typed field.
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

Map<String, dynamic>? _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

/// Every map entry of [raw] parsed with [fromJson]; anything else is skipped.
List<T>? _asList<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return null;
  return raw
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

/// `GET` / `PATCH settings` envelope. The settings sit at `data.settings`.
class SettingsModel {
  bool? status;
  String? message;
  SettingsData? data;

  SettingsModel({this.status, this.message, this.data});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    status = _asBool(json['status']);
    message = _asString(json['message']);
    final raw = _asMap(json['data']);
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
    final raw = _asMap(json['settings']);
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
    contactMethod = _asString(json['contact_method']);
    contactMethods = _asList(json['contact_methods'], ContactMethod.fromJson);
    canChat = _asBool(json['can_chat']);
    canCall = _asBool(json['can_call']);
    contactPhone = _asString(json['contact_phone']);
    storeName = _asString(json['store_name']);
    storeAddress = _asString(json['store_address']);
    notifyNewProducts = _asBool(json['notify_new_products']);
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
    value = _asString(json['value']);
    label = _asString(json['label']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['value'] = value;
    jsonData['label'] = label;
    return jsonData;
  }
}
