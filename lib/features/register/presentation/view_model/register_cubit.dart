import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';

import 'package:by3ly/core/app_services/local_services/cache_helper.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/utils/app_consts/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/register_model.dart';
import '../../data/models/register_request.dart';
import '../../data/repos/register_repo.dart';
import 'birth_date.dart';
import 'register_states.dart';

/// Screen-scoped sign-up form: the fields, the profile picture and the submit.
class RegisterCubit extends Cubit<RegisterStates> {
  RegisterCubit(this.registerRepo, {ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker(),
      super(RegisterInitialState());

  final RegisterRepo registerRepo;
  final ImagePicker _imagePicker;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  /// Shows the picked birth date (and the age) in the form.
  final TextEditingController birthDateController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  DateTime? birthDate;
  File? profileImage;

  bool get isSubmitting => state is RegisterSubmittingState;

  /// Age in full years as of today, or null with no birth date picked.
  int? get age {
    final date = birthDate;
    return date == null ? null : ageOn(date, DateTime.now());
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    emit(RegisterPasswordVisibilityChangedState());
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword = !obscureConfirmPassword;
    emit(RegisterPasswordVisibilityChangedState());
  }

  /// Stores [date] and shows [label] in the birth date field.
  void setBirthDate(DateTime date, {required String label}) {
    birthDate = date;
    birthDateController.text = label;
    emit(RegisterBirthDateChangedState());
  }

  Future<void> pickProfileImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null || isClosed) return;
      profileImage = File(picked.path);
      emit(RegisterImageChangedState());
    } catch (e) {
      logWarning('RegisterCubit pickProfileImage failed: $e');
    }
  }

  /// Validates the form and, if it passes, registers with its values.
  Future<void> submit() async {
    if (isSubmitting) return;
    final valid = formKey.currentState?.validate() ?? false;
    final age = this.age;
    if (!valid || age == null) return;

    await register(
      RegisterRequest(
        phone: phoneController.text.trim(),
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        age: age,
        imagePath: profileImage?.path,
      ),
    );
  }

  /// Sends [request]. On success the email is cached for the OTP and
  /// free-ads welcome flows and the form is cleared.
  Future<void> register(RegisterRequest request) async {
    if (isSubmitting) return;
    emit(RegisterSubmittingState());

    final result = await registerRepo.register(request);
    if (isClosed) return;
    await result.fold(
      (failure) async {
        logWarning('RegisterCubit register failed: ${failure.errMessage}');
        emit(RegisterErrorState(failure.errMessage));
      },
      (model) async {
        if (model.status != true) {
          emit(
            RegisterErrorState(
              model.message ?? LocaleKeys.errorUnexpected.tr(),
            ),
          );
          return;
        }
        final email = _resolveEmail(model, request);
        await _cacheEmail(email);
        if (isClosed) return;
        _clearForm();
        emit(
          RegisterSuccessState(
            email: email,
            message: model.message,
            otp: model.data?.activationCode,
          ),
        );
      },
    );
  }

  String _resolveEmail(RegisterModel model, RegisterRequest request) {
    final email = model.data?.resolvedEmail?.trim() ?? '';
    return email.isNotEmpty ? email : request.email.trim();
  }

  Future<void> _cacheEmail(String email) async {
    if (email.isEmpty) return;
    // Lets a later login of this not-yet-activated account open the OTP.
    await CacheHelper.saveData(key: StorageKeys.email, value: email);
    // Home shows the free-ads welcome once, after activation.
    await CacheHelper.saveData(
      key: StorageKeys.pendingFreeAdsWelcome,
      value: email.toLowerCase(),
    );
  }

  void _clearForm() {
    phoneController.clear();
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    birthDateController.clear();
    birthDate = null;
    profileImage = null;
  }

  @override
  Future<void> close() {
    phoneController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    birthDateController.dispose();
    return super.close();
  }
}
