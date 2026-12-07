import 'package:cherry_toast/cherry_toast.dart';
import 'package:flutter/material.dart';

class Toast {
  static void showSuccessToast({
    required String msg,
    required BuildContext context,
    Duration? duration,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = scheme.onSurface;

    CherryToast.success(
      backgroundColor: scheme.surfaceContainerHigh,
      toastDuration: duration ?? const Duration(milliseconds: 3000),
      width: MediaQuery.of(context).size.width * 0.8,
      title: Text(
        msg,
        style: TextStyle(color: textColor),
      ),
    ).show(context);
  }

  static void showErrorToast({
    required String msg,
    required BuildContext context,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = scheme.onSurface;

    CherryToast.error(
      backgroundColor: scheme.surfaceContainerHigh,
      width: MediaQuery.of(context).size.width * 0.8,
      title: Text(
        msg,
        style: TextStyle(color: textColor),
      ),
    ).show(context);
  }
}
