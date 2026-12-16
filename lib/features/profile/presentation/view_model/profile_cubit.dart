import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/app_services/local_services/session_manager.dart';
import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:by3ly/core/errors/error_handler.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/shared_cubits/session_scoped.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/profile_data_model.dart';
import '../../data/repos/profile_repos.dart';
import 'profile_states.dart';

/// App-wide signed-in user: the profile and the logout.
class ProfileCubit extends Cubit<ProfileStates>
    with SessionScoped<ProfileStates> {
  ProfileCubit(this.profileRepos) : super(ProfileInitialState()) {
    listenForLogout();
    // Publishing / deleting / pausing an ad changes `ads_limit` on the
    // server, so refresh quietly to keep the remaining-ads count current.
    _adsChangesSub = AdsChanges.stream.listen((_) {
      if (profileModel != null) refreshProfileSilently();
    });
  }

  final ProfileRepos profileRepos;
  late final StreamSubscription<void> _adsChangesSub;

  ProfileModel? profileModel;

  /// Shared by callers that ask for the profile while a fetch is running.
  Future<void>? _pendingFetch;

  /// Bumped on every clear, so a fetch started before a logout can't bring
  /// the old user back.
  int _session = 0;

  User? get user => profileModel?.data?.user;

  bool get isLoggingOut => state is ProfileLoggingOutState;

  /// Server-controlled payment switch, shared by all payment entry points.
  /// Off when the backend platform version differs from the installed one
  /// ([AppVersionGate]) or the profile's `payment_available` is false.
  /// Defaults to true while the profile is not loaded yet / field is absent.
  bool get paymentsEnabled =>
      AppVersionGate.paymentsAllowed && (user?.isPaymentAvailable ?? true);

  /// Fetches the profile unless it is loaded or already loading.
  void loadIfNeeded() {
    if (profileModel == null && _pendingFetch == null) getProfile();
  }

  /// Fetches the profile, showing the loading state. Concurrent calls share
  /// one request.
  Future<void> getProfile() {
    final pending = _pendingFetch;
    if (pending != null) return pending;
    late final Future<void> fetch;
    fetch = _fetch(silent: false).whenComplete(() {
      if (identical(_pendingFetch, fetch)) _pendingFetch = null;
    });
    return _pendingFetch = fetch;
  }

  /// Same as [getProfile] without the loading state, so screens that already
  /// show the profile don't flash a loader. Failures keep the last profile.
  Future<void> refreshProfileSilently() => _fetch(silent: true);

  Future<void> _fetch({required bool silent}) async {
    final session = _session;
    if (!silent) emit(ProfileLoadingState());

    final result = await profileRepos.getProfileData();
    if (isClosed || session != _session) return;
    result.fold(
      (failure) {
        logWarning('ProfileCubit getProfile failed: ${failure.errMessage}');
        if (!silent) emit(ProfileErrorState(failure.errMessage));
      },
      (model) {
        if (model.status == false) {
          logWarning('ProfileCubit getProfile rejected: ${model.message}');
          if (!silent) {
            emit(
              ProfileErrorState(
                model.message ?? LocaleKeys.errorUnexpected.tr(),
              ),
            );
          }
          return;
        }
        profileModel = model;
        emit(ProfileLoadedState(model));
      },
    );
  }

  /// Drops the loaded profile (before a fresh login, for instance).
  void clearProfile() {
    _forgetProfile();
    emit(ProfileInitialState());
  }

  /// Server logout is best-effort: the request is attempted, but the local
  /// session is always cleared, even when the server is offline or returns
  /// an error. [ProfileLoggedOutState] is emitted only after the cleanup.
  Future<void> logout() async {
    if (isLoggingOut) return;
    emit(ProfileLoggingOutState());

    String? message;
    String? serverError;
    try {
      final result = await profileRepos.logout();
      result.fold(
        (failure) => serverError = failure.errMessage,
        (model) => message = model.message,
      );
    } catch (e) {
      // The repo folds errors into `Left`, but an unexpected throw must
      // never keep the user signed in.
      serverError = handleError(e).errMessage;
    }
    if (serverError != null) {
      logWarning('ProfileCubit logout server error: $serverError');
    }

    // [onLoggedOut] drops the profile as soon as the session ends.
    await SessionManager.logout();
    if (isClosed) return;
    emit(ProfileLoggedOutState(message: message, serverError: serverError));
  }

  /// Every logout path (button, 401, delete account...) ends here. During
  /// [logout] the state stays [ProfileLoggingOutState] until it finishes.
  @override
  void onLoggedOut() {
    _forgetProfile();
    if (state is! ProfileLoggingOutState) emit(ProfileInitialState());
  }

  void _forgetProfile() {
    _session++;
    _pendingFetch = null;
    profileModel = null;
  }

  @override
  Future<void> close() {
    _adsChangesSub.cancel();
    return super.close();
  }
}
