/// The sign-in payload.
class LoginRequest {
  const LoginRequest({
    required this.phone,
    required this.password,
    this.deviceToken = '',
  });

  final String phone;
  final String password;

  /// FCM token of this device; empty when it isn't known yet.
  final String deviceToken;

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'password': password,
    'device_token': deviceToken,
  };

  @override
  String toString() =>
      'LoginRequest(phone: $phone, hasDeviceToken: ${deviceToken.isNotEmpty})';
}
