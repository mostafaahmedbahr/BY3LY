/// The account activation payload.
class VerifyOtpRequest {
  const VerifyOtpRequest({
    required this.email,
    required this.otp,
    this.deviceToken = '',
  });

  final String email;
  final String otp;

  /// FCM token of this device; empty when it isn't known yet.
  final String deviceToken;

  Map<String, dynamic> toJson() => {
    'email': email,
    'otp': otp,
    'device_token': deviceToken,
  };

  @override
  String toString() =>
      'VerifyOtpRequest(email: $email, hasDeviceToken: ${deviceToken.isNotEmpty})';
}
