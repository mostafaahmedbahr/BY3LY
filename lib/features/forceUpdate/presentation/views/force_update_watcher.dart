import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';

import 'package:flutter/material.dart';
import 'package:by3ly/core/extensions/log.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'force_update_view.dart';

/// Calls the `app-version` API every time the app comes back to the
/// foreground. When the app is reopened from the background, Android/iOS keep
/// it in memory and show the last screen, so SplashView (the cold-start
/// check) does not run again: this watcher covers that case.
///
/// * While the check runs, [ForceUpdateResumeBarrier] blocks touches so the
///   user cannot use the app before the answer (at most the 6 s timeout of
///   [ForceUpdateService.check]; any error lets the app continue).
/// * Update required and not shown yet: [ForceUpdateView] replaces the whole
///   navigation stack.
/// * Update screen shown but no longer required (backend changed): the app
///   restarts from the splash screen.
/// * Also refreshes [AppVersionGate.paymentsAllowed] on every reopen.
class ForceUpdateWatcher {
  ForceUpdateWatcher._();

  static AppLifecycleListener? _listener;

  /// True while the resume check is running; drives [ForceUpdateResumeBarrier].
  static final ValueNotifier<bool> checking = ValueNotifier(false);

  /// True while [ForceUpdateView] is on screen, so it is not pushed twice.
  static bool isShowing = false;

  static void start() {
    _listener ??= AppLifecycleListener(onResume: _onResume);
  }

  static Future<void> _onResume() async {
    if (checking.value) return;
    checking.value = true;
    logSuccess('[ForceUpdate] app resumed: checking version');
    try {
      final update = await ForceUpdateService.check();
      final navigator = getIt<AppRouter>().navigatorKey.currentState;
      if (navigator == null) return;

      if (update.isRequired && !isShowing) {
        isShowing = true;
        navigator.pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => ForceUpdateView(
              storeUrl: update.storeUrl,
              message: update.message,
            ),
          ),
          (_) => false,
        );
      } else if (!update.isRequired && isShowing) {
        isShowing = false;
        navigator.pushNamedAndRemoveUntil(Routes.splashView, (_) => false);
      }
    } finally {
      checking.value = false;
    }
  }
}
