import 'package:flutter/material.dart';

/// Soft cross-fade route used to leave the splash.
class SplashFadeRoute extends PageRouteBuilder<void> {
  SplashFadeRoute({required Widget page})
    : super(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
      );
}
