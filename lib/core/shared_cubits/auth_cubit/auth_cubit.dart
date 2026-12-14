import 'dart:async';

import '../../../main_importants.dart';
import '../../utils/app_consts/storage_keys.dart';
import 'auth_states.dart';

/// App-wide session state: guest, logged in or logged out.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  bool isGuest = false;
  String? userToken;

  /// The secure, in-memory-backed token manager is the single source of truth.
  void checkAuthStatus() {
    userToken = CacheTokenManger.userToken;
    isGuest = CacheHelper.getData(key: StorageKeys.isGuest) == true;

    if (isGuest) {
      emit(const AuthGuestState());
    } else if (userToken != null) {
      emit(const AuthLoggedInState());
    } else {
      emit(const AuthLoggedOutState());
    }
  }

  void loginAsGuest() {
    isGuest = true;
    userToken = null;
    // The in-memory mirror updates synchronously; persistence can finish later.
    unawaited(CacheHelper.saveData(key: StorageKeys.isGuest, value: true));
    // The secure token is intentionally kept so an existing session survives.
    emit(const AuthGuestState());
  }

  /// [CacheTokenManger.saveUserToken] already persists the token securely
  /// (login/OTP cubits), so only the local state flags are updated here.
  void loginWithToken(String userToken) {
    isGuest = false;
    this.userToken = userToken;
    unawaited(CacheHelper.saveData(key: StorageKeys.isGuest, value: false));
    emit(const AuthLoggedInState());
  }

  void logout() {
    isGuest = false;
    userToken = null;
    unawaited(CacheTokenManger.clearUserToken());
    unawaited(CacheHelper.removeData(key: StorageKeys.isGuest));
    emit(const AuthLoggedOutState());
  }
}
