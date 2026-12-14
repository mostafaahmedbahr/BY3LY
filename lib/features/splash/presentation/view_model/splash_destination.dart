import 'package:by3ly/core/app_services/local_services/cache_token.dart';
import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/forceUpdate/presentation/views/force_update_view.dart';
import 'package:by3ly/features/forceUpdate/presentation/views/force_update_watcher.dart';
import 'package:by3ly/features/layout/presentation/views/layout_view.dart';
import 'package:by3ly/features/onBoarding/presentation/views/on_boarding_view.dart';
import 'package:flutter/widgets.dart';

/// Decides which screen follows the splash.
abstract final class SplashDestination {
  static Widget resolve(ForceUpdateResult update) {
    if (update.isRequired) {
      ForceUpdateWatcher.isShowing = true;
      return ForceUpdateView(
        storeUrl: update.storeUrl,
        message: update.message,
      );
    }
    final hasSession = CacheTokenManger.userToken != null || GuestGuard.isGuest;
    return hasSession ? const LayoutView() : const OnBoardingView();
  }
}
