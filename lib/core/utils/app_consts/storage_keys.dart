class StorageKeys {
  const StorageKeys._();

  static const String language = 'language';

  /// Legacy plaintext token key. Kept only for one-time migration cleanup;
  /// the live token lives exclusively in FlutterSecureStorage.
  static const String userToken = 'userToken';
  static const String isGuest = 'isGuest';
  static const String userPhone = 'userPhone';
  static const String userId = 'userId';
  static const String userEmail = 'userEmail';

  /// Account email is written under this key by the auth cubits.
  static const String email = 'email';
  static const String isActive = 'isActive';
  static const String requiresOtp = 'requiresOtp';
  static const String fcmToken = 'fcmToken';
  static const String fcmTokenSynced = 'fcmTokenSynced';
  static const String isDarkMode = 'isDarkMode';
  static const String firstRun = 'firstRun';
  static const String otp = 'otp';

  /// Email of an account that has just registered and hasn't seen the
  /// "you have free ads" welcome dialog yet. Cleared once it's shown, so the
  /// dialog appears only once and only for new accounts.
  static const String pendingFreeAdsWelcome = 'pendingFreeAdsWelcome';
}
