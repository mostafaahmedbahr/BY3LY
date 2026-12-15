import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/notifications/device_token_sync.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/login_model.dart';
import '../../data/models/login_request.dart';
import '../../data/repos/login_repo.dart';
import 'login_states.dart';

/// Screen-scoped sign-in form: the fields, the submit and the
/// "forgot password" request.
class LoginCubit extends Cubit<LoginStates> {
  LoginCubit(this.loginRepo) : super(LoginInitialState());

  static LoginCubit get(BuildContext context) =>
      BlocProvider.of<LoginCubit>(context);

  final LoginRepo loginRepo;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;

  bool get isSubmitting => state is LoginSubmittingState;
  bool get isResettingPassword => state is ResetPasswordSubmittingState;

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    emit(LoginPasswordVisibilityChangedState());
  }

  /// Validates the form and, if it passes, signs in with its values.
  Future<void> submit() async {
    if (isSubmitting) return;
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) return;

    await login(
      LoginRequest(
        phone: phoneController.text.trim(),
        password: passwordController.text,
        deviceToken:
            CacheHelper.getData(key: StorageKeys.fcmToken)?.toString() ?? '',
      ),
    );
  }

  /// Sends [request]. An activated account is signed in; one that isn't
  /// activated yet is sent to the OTP screen.
  Future<void> login(LoginRequest request) async {
    if (isSubmitting) return;
    emit(LoginSubmittingState());

    final result = await loginRepo.login(request);
    if (isClosed) return;
    await result.fold(
      (failure) async {
        logWarning('LoginCubit login failed: ${failure.errMessage}');
        emit(LoginErrorState(failure.errMessage));
      },
      (model) async {
        final data = model.data;
        if (model.status != true || data == null) {
          final message = model.message?.trim() ?? '';
          emit(
            LoginErrorState(
              message.isNotEmpty ? message : LocaleKeys.loginFailed.tr(),
            ),
          );
          return;
        }
        if (data.isActive == true) {
          await _onActivated(model, data);
        } else {
          await _onNotActivated(data);
        }
      },
    );
  }

  Future<void> _onActivated(LoginModel model, Data data) async {
    final token = data.user?.token ?? '';
    try {
      await CacheTokenManger.saveUserToken(token);
    } catch (e) {
      // Secure storage is best-effort: a failing keychain must not block
      // login, the in-memory token still authenticates this session.
      logError('LoginCubit: token persist failed: $e');
    }
    await CacheHelper.saveData(key: StorageKeys.email, value: data.user?.email);
    await CacheHelper.saveData(key: StorageKeys.isActive, value: true);
    // Login already sends device_token; this makes sure the server is synced
    // even if that field was missing or rejected.
    unawaited(DeviceTokenSync.sync(force: true));
    if (isClosed) return;
    emit(LoginSuccessState(token: token, message: model.message));
  }

  Future<void> _onNotActivated(Data data) async {
    // The not-active response may omit the email: keep the one saved at
    // registration instead of wiping it.
    final responseEmail = data.user?.email?.trim() ?? '';
    if (responseEmail.isNotEmpty) {
      await CacheHelper.saveData(key: StorageKeys.email, value: responseEmail);
    }
    await CacheHelper.saveData(
      key: StorageKeys.requiresOtp,
      value: data.requiresOtp,
    );
    await CacheHelper.saveData(key: StorageKeys.isActive, value: data.isActive);
    if (isClosed) return;
    final email = responseEmail.isNotEmpty
        ? responseEmail
        : CacheHelper.getData(key: StorageKeys.email)?.toString() ?? '';
    emit(LoginNotActivatedState(email: email));
  }

  Future<void> resetPassword({required String email}) async {
    if (isResettingPassword) return;
    emit(ResetPasswordSubmittingState());

    final result = await loginRepo.resetPassword(email: email.trim());
    if (isClosed) return;
    result.fold(
      (failure) {
        final error = failure.errMessage.trim();
        emit(
          ResetPasswordErrorState(
            error.isNotEmpty ? error : LocaleKeys.resetPasswordFailed.tr(),
          ),
        );
      },
      (message) {
        final text = message.trim();
        emit(
          ResetPasswordSuccessState(
            text.isNotEmpty ? text : LocaleKeys.resetPasswordEmailSent.tr(),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    phoneController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
