import 'dart:async';

import 'package:by3ly/core/app_services/remote_services/force_update_service.dart';

import '../../../../main_importants.dart';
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
    debugPrint('🟢 [ForceUpdate] app resumed: checking version');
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

/// Wraps the whole app (MaterialApp.builder). While
/// [ForceUpdateWatcher.checking] is true it swallows every touch; the dimmed
/// loader only appears if the check takes longer than a moment, so fast
/// answers do not flash a spinner.
class ForceUpdateResumeBarrier extends StatelessWidget {
  const ForceUpdateResumeBarrier({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<bool>(
          valueListenable: ForceUpdateWatcher.checking,
          builder: (_, isChecking, _) =>
              isChecking ? const _CheckingOverlay() : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _CheckingOverlay extends StatefulWidget {
  const _CheckingOverlay();

  @override
  State<_CheckingOverlay> createState() => _CheckingOverlayState();
}

class _CheckingOverlayState extends State<_CheckingOverlay> {
  static const _showLoaderAfter = Duration(milliseconds: 300);

  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_showLoaderAfter, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.25),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.mainColor),
            ),
          ),
        ),
      ),
    );
  }
}
