import 'dart:async';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/notifications/device_token_sync.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../data/models/otp_model.dart';
import '../../data/models/verify_otp_request.dart';
import '../../data/repos/otp_repo.dart';
import 'otp_states.dart';

/// Screen-scoped account activation: the code field, the verify request and
/// the resend cooldown.
class OtpCubit extends Cubit<OtpStates> {
  OtpCubit(this.otpRepo, {String email = ''})
    : _email = email.trim(),
      super(OtpInitialState()) {
    startResendCountdown();
  }

  static OtpCubit get(BuildContext context) =>
      BlocProvider.of<OtpCubit>(context);

  static const int codeLength = 6;
  static const int resendCooldownSeconds = 60;

  final OtpRepo otpRepo;
  final String _email;

  final TextEditingController pinController = TextEditingController();

  /// Shakes the pin field when the code is incomplete or rejected.
  final StreamController<ErrorAnimationType> pinErrorController =
      StreamController<ErrorAnimationType>.broadcast();

  /// Seconds until the code can be resent; 0 means it can be resent now.
  /// Kept out of the state stream so a tick never hides a request in flight.
  final ValueNotifier<int> resendCountdown = ValueNotifier<int>(0);
  Timer? _countdownTimer;

  /// The email the code was sent to: the screen argument, or the one saved
  /// at registration / login when the screen was opened without one.
  String get email => _email.isNotEmpty
      ? _email
      : CacheHelper.getData(key: StorageKeys.email)?.toString() ?? '';

  bool get isVerifying => state is VerifyOtpSubmittingState;
  bool get isResending => state is ResendOtpSubmittingState;
  bool get canResend => resendCountdown.value == 0 && !isResending;

  void startResendCountdown() {
    _countdownTimer?.cancel();
    resendCountdown.value = resendCooldownSeconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = resendCountdown.value - 1;
      resendCountdown.value = next < 0 ? 0 : next;
      if (next <= 0) timer.cancel();
    });
  }

  /// Verifies the typed code if it is complete; shakes the field otherwise.
  Future<void> submit() async {
    if (isVerifying) return;
    final code = pinController.text.trim();
    if (code.length != codeLength) {
      _shakePin();
      return;
    }
    await verifyOtp(
      VerifyOtpRequest(
        email: email,
        otp: code,
        deviceToken:
            CacheHelper.getData(key: StorageKeys.fcmToken)?.toString() ?? '',
      ),
    );
  }

  Future<void> verifyOtp(VerifyOtpRequest request) async {
    if (isVerifying) return;
    emit(VerifyOtpSubmittingState());

    final result = await otpRepo.verifyOtp(request);
    if (isClosed) return;
    await result.fold(
      (failure) async {
        logWarning('OtpCubit verifyOtp failed: ${failure.errMessage}');
        _shakePin();
        emit(VerifyOtpErrorState(failure.errMessage));
      },
      (model) async {
        if (model.status != true) {
          _shakePin();
          emit(VerifyOtpErrorState(model.message?.trim() ?? ''));
          return;
        }
        await _onVerified(model, request.email);
      },
    );
  }

  Future<void> _onVerified(OtpModel model, String requestEmail) async {
    final token = model.data?.resolvedToken ?? '';
    if (token.isNotEmpty) {
      try {
        await CacheTokenManger.saveUserToken(token);
      } catch (e) {
        // Secure storage is best-effort: the in-memory token still
        // authenticates the user this session.
        logError('OtpCubit: token persist failed: $e');
      }
      await CacheHelper.saveData(key: StorageKeys.isGuest, value: false);
      // Verify already sends device_token; this makes sure the server is
      // synced even if that field was missing or rejected.
      unawaited(DeviceTokenSync.sync(force: true));
    }
    final emailToSave = model.data?.resolvedEmail ?? requestEmail;
    if (emailToSave.isNotEmpty) {
      await CacheHelper.saveData(key: StorageKeys.email, value: emailToSave);
    }
    if (isClosed) return;
    emit(VerifyOtpSuccessState(token: token, message: model.message));
  }

  /// Requests a new code and restarts the cooldown.
  Future<void> resendOtp() async {
    if (!canResend) return;
    emit(ResendOtpSubmittingState());
    startResendCountdown();

    final result = await otpRepo.resendOtp(email: email);
    if (isClosed) return;
    result.fold((failure) => emit(ResendOtpErrorState(failure.errMessage)), (
      model,
    ) {
      if (model.status != true) {
        emit(ResendOtpErrorState(model.message?.trim() ?? ''));
        return;
      }
      final message = '${model.message ?? ''} ${model.data?.code ?? ''}';
      emit(ResendOtpSuccessState(message.trim()));
    });
  }

  void _shakePin() {
    if (!pinErrorController.isClosed) {
      pinErrorController.add(ErrorAnimationType.shake);
    }
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    resendCountdown.dispose();
    pinErrorController.close();
    pinController.dispose();
    return super.close();
  }
}
