import 'dart:async';
import 'dart:typed_data';

import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/routing/app_router.dart';
import 'package:by3ly/features/helpSupport/presentation/views/help_support_view.dart';
import 'package:by3ly/features/helpSupportChat/presentation/views/help_support_chat_view.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../view_model/screenshot_feedback_controller.dart';
import 'screenshot_feedback_sheet.dart';

/// Wraps the app: makes it capturable and opens the feedback sheet each time
/// the user takes a screenshot.
class ScreenshotFeedbackScope extends StatefulWidget {
  const ScreenshotFeedbackScope({super.key, required this.child});

  final Widget child;

  @override
  State<ScreenshotFeedbackScope> createState() =>
      _ScreenshotFeedbackScopeState();
}

class _ScreenshotFeedbackScopeState extends State<ScreenshotFeedbackScope> {
  StreamSubscription<dynamic>? _subscription;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    _subscription = ScreenshotFeedbackController.listen(_onScreenshot);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _onScreenshot(Uint8List png) async {
    // A screenshot of the sheet itself shouldn't stack another sheet.
    if (_sheetOpen) return;
    final navigator = getIt<AppRouter>().navigatorKey.currentState;
    if (navigator == null || !navigator.mounted) return;

    _sheetOpen = true;
    final action = await showScreenshotFeedbackSheet(navigator.context, png);
    _sheetOpen = false;
    if (action == null || !navigator.mounted) return;

    final Widget page = switch (action) {
      ScreenshotFeedbackAction.reportProblem => const HelpSupportView(),
      ScreenshotFeedbackAction.suggestion => const HelpSupportChatView(),
    };
    navigator.push(
      PageTransition(type: PageTransitionType.rightToLeft, child: page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: ScreenshotFeedbackController.boundaryKey,
      child: widget.child,
    );
  }
}
