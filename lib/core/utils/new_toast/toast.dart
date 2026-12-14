import 'package:cherry_toast/cherry_toast.dart';
import 'package:flutter/material.dart';

/// Single entry point for every toast in the app, so they all share the same
/// theme-aware colors (readable in both light and dark mode).
class Toast {
  const Toast._();

  static const _defaultDuration = Duration(milliseconds: 3000);

  static void showSuccessToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) => _show(context, msg, duration, CherryToast.success);

  static void showErrorToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) => _show(context, msg, duration, CherryToast.error);

  static void showInfoToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) => _show(context, msg, duration, CherryToast.info);

  static void _show(
    BuildContext context,
    String msg,
    Duration? duration,
    CherryToast Function({
      required Text title,
      Color backgroundColor,
      Duration toastDuration,
      double? width,
      TextDirection textDirection,
    })
    toast,
  ) {
    final colors = Theme.of(context).colorScheme;
    toast(
      title: Text(msg, style: TextStyle(color: colors.onSurface)),
      backgroundColor: colors.surfaceContainerHigh,
      toastDuration: duration ?? _defaultDuration,
      width: MediaQuery.sizeOf(context).width * 0.8,
      // CherryToast defaults to LTR, which misaligns Arabic toasts.
      textDirection: Directionality.of(context),
    ).show(context);
  }
}
