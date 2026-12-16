import 'dart:async';

import 'package:easy_localization/easy_localization.dart';

import '../../features/layout/presentation/view_model/layout_cubit.dart';
import '../../features/layout/presentation/view_model/layout_tab.dart';
import '../../lang/locale_keys.dart';
import '../app_services/local_services/session_manager.dart';
import '../app_services/remote_services/api_service.dart';
import '../app_services/remote_services/service_locator.dart';
import '../utils/new_toast/toast.dart';
import 'app_router.dart';
import 'routes.dart';

/// The UI side of session events. The data layer ([SessionManager],
/// [ApiService]) only reports what happened; this class decides what the
/// user sees.
///
/// * Any logout: the bottom navigation goes back to the home tab.
/// * The backend revoked the token ([ApiService.onUnauthorized]): a toast
///   tells the user, and the login screen replaces the whole stack.
class SessionWatcher {
  SessionWatcher._();

  static StreamSubscription<void>? _loggedOutSub;
  static StreamSubscription<void>? _unauthorizedSub;

  /// Call once at startup, after the service locator is ready and before
  /// anything can log out.
  static void start() {
    // [SessionManager.loggedOut] is synchronous: the tab is already reset
    // when `logout()` returns, before any caller navigates.
    _loggedOutSub ??= SessionManager.loggedOut.listen(
      (_) => LayoutCubit.pageIndex = LayoutTab.home,
    );
    _unauthorizedSub ??= getIt<ApiService>().onUnauthorized.listen(
      (_) => _showLogin(),
    );
  }

  static void _showLogin() {
    final navigatorKey = getIt<AppRouter>().navigatorKey;
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    Toast.showErrorToast(
      msg: LocaleKeys.youLoggedOutPleaseLoginAgain.tr(),
      context: context,
    );
    // Not awaited: the returned future only completes when login is popped.
    unawaited(
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.loginView,
        (route) => false,
      ),
    );
  }

  /// For tests.
  static void stop() {
    // Not awaited, as in `SessionScoped.close`: the cancel future of a
    // broadcast subscription never completes under fake async.
    unawaited(_loggedOutSub?.cancel());
    unawaited(_unauthorizedSub?.cancel());
    _loggedOutSub = null;
    _unauthorizedSub = null;
  }
}
