import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'dart:async';
import 'dart:io';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';

import 'package:by3ly/core/app_services/local_services/secure_storage_service.dart';
import 'package:by3ly/features/profile/data/models/profile_data_model.dart';
import 'package:by3ly/features/profile/data/repos/profile_repos.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/app_services/local_services/cache_helper.dart';
import '../../../../core/app_services/local_services/cache_token.dart';
import '../../../../core/utils/app_consts/storage_keys.dart';
import '../../../deleteAccount/data/models/delete_account_model.dart';
import '../../data/models/logout_model.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  ProfileCubit(this.profileRepos) : super(ProfileInitState()) {
    // Publishing / deleting / pausing an ad changes `ads_limit` on the
    // server → refresh the profile quietly so the remaining-ads count is
    // always current.
    _adsChangesSub = AdsChanges.stream.listen((_) {
      if (profileModel != null) refreshProfileSilently();
    });
  }

  late final StreamSubscription<void> _adsChangesSub;

  @override
  Future<void> close() {
    _adsChangesSub.cancel();
    return super.close();
  }

  static ProfileCubit get(BuildContext context) =>
      BlocProvider.of<ProfileCubit>(context);

  final ProfileRepos profileRepos;

  /// Locally-picked avatar (before the edit form is submitted).
  File? file;

  final ImagePicker _picker = ImagePicker();

  /// Pick an image for the profile photo and preview it locally. The actual
  /// upload happens when the user saves the update-profile form.
  Future<void> uploadOnlyImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked != null) {
        file = File(picked.path);
        emit(UploadImageInProfileSuccessState());
      }
    } catch (e) {
      logWarning('Picking profile image failed: $e');
    }
  }

  ProfileModel? profileModel;

  /// Server-controlled payment switch, shared by all payment entry points.
  /// Off when the backend platform version differs from the installed one
  /// ([AppVersionGate]) or the profile's `payment_available` is false.
  /// Defaults to true while the profile is not loaded yet / field is absent.
  bool get paymentsEnabled =>
      AppVersionGate.paymentsAllowed &&
      (profileModel?.data?.user?.isPaymentAvailable ?? true);

  /// Clear cached profile (call on logout / before fresh login).
  void clearProfile() {
    profileModel = null;
    file = null;
    emit(ProfileInitState());
  }

  Future<void> getProfile() async {
    emit(GetProfileDataLoadingState());
    var result = await profileRepos.getProfileData();
    return result.fold(
      (failure) {
        emit(GetProfileDataErrorState(failure.errMessage));
      },
      (data) {
        profileModel = data;
        emit(GetProfileDataSuccessState(data));
      },
    );
  }

  /// Same as [getProfile] but without the loading state, so screens that
  /// already show the profile don't flash a loader. Failures keep the
  /// last loaded profile.
  Future<void> refreshProfileSilently() async {
    final result = await profileRepos.getProfileData();
    if (isClosed) return;
    result.fold((_) {}, (data) {
      profileModel = data;
      emit(GetProfileDataSuccessState(data));
    });
  }

  LogoutModel? logoutModel;

  /// Server logout is best-effort: the request is attempted, but the local
  /// session is always cleared, even when the server is offline or returns an
  /// error. A terminal state is emitted only after cleanup is complete.
  Future<void> logout() async {
    emit(LogoutLoadingState());

    LogoutModel? serverResult;
    String? serverError;
    try {
      final result = await profileRepos.logout();
      result.fold(
        (failure) => serverError = failure.errMessage,
        (data) => serverResult = data,
      );
    } catch (e) {
      // The repo normally folds errors into `Left`, but never let an
      // unexpected throw keep the user signed in.
      serverError = e.toString();
    }

    // Clear the session BEFORE emitting a terminal state so the UI never
    // observes a logged-in state after the user asked to log out.
    await _clearSession();

    if (serverResult != null) {
      logoutModel = serverResult;
      emit(LogoutSuccessState(serverResult!));
    } else {
      emit(LogoutErrorState(serverError ?? 'Logout failed'));
    }
  }

  DeleteAccountModel? deleteAccountModel;

  Future<void> deleteAccount() async {
    emit(DeleteAccountLoadingState());
    var result = await profileRepos.deleteAccount();
    return result.fold(
      (failure) {
        emit(DeleteAccountErrorState(failure.errMessage));
      },
      (data) async {
        deleteAccountModel = data;
        await _clearSession();
        emit(DeleteAccountSuccessState(data));
      },
    );
  }

  /// Remove every locally held piece of session state. Called on logout and
  /// account deletion; must never depend on a successful server response.
  Future<void> _clearSession() async {
    profileModel = null;
    file = null;
    logoutModel = null;

    CacheTokenManger.userToken = null;
    await CacheTokenManger.clearUserToken();
    // Wipe any other app-owned secure entries, not just the bearer token.
    await SecureStorageService.instance.deleteAllData();

    await CacheHelper.clearUserData();
    await CacheHelper.removeData(key: StorageKeys.isGuest);
    await CacheHelper.removeData(key: 'email');
    await CacheHelper.removeData(key: 'isActive');
    await CacheHelper.removeData(key: 'requiresOtp');
    await CacheHelper.removeData(key: StorageKeys.fcmToken);
    await CacheHelper.removeData(key: StorageKeys.fcmTokenSynced);
  }
}
