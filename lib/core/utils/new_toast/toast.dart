import 'package:cherry_toast/cherry_toast.dart';
import 'package:flutter/material.dart';

/// Single entry point for every toast in the app, so they all share the same
/// theme-aware colors (readable in both light and dark mode).
class Toast {
  static const _defaultDuration = Duration(milliseconds: 3000);

  static Color _background(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHigh;

  static Text _title(BuildContext context, String msg) => Text(
    msg,
    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
  );

  static double _width(BuildContext context) =>
      MediaQuery.of(context).size.width * 0.8;

  static void showSuccessToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) {
    CherryToast.success(
      backgroundColor: _background(context),
      toastDuration: duration ?? _defaultDuration,
      width: _width(context),
      title: _title(context, msg),
    ).show(context);
  }

  static void showErrorToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) {
    CherryToast.error(
      backgroundColor: _background(context),
      toastDuration: duration ?? _defaultDuration,
      width: _width(context),
      title: _title(context, msg),
    ).show(context);
  }

  static void showInfoToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) {
    CherryToast.info(
      backgroundColor: _background(context),
      toastDuration: duration ?? _defaultDuration,
      width: _width(context),
      title: _title(context, msg),
    ).show(context);
  }
}
