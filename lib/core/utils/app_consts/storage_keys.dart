class StorageKeys {
  static const String language = 'language';

  /// Legacy plaintext token key. Kept only for one-time migration cleanup;
  /// the live token lives exclusively in FlutterSecureStorage.
  static const String userToken = 'userToken';
  static const String refreshToken = 'refreshToken';
  static const String isGuest = 'isGuest';
  static const String userPhone = 'userPhone';
  static const String userId = 'userId';
  static const String userEmail = 'userEmail';

  /// Account email is written under this key by the auth cubits.
  static const String email = 'email';
  static const String isActive = 'isActive';
  static const String requiresOtp = 'requiresOtp';
  static const String userFirstName = 'userFirstName';
  static const String userLastName = 'userLastName';
  static const String userName = 'userName';
  static const String fcmToken = 'fcmToken';
  static const String fcmTokenSynced = 'fcmTokenSynced';
  static const String isDarkMode = 'isDarkMode';
}
