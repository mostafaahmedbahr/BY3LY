import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Last list row while the next page loads, or a retry button if it failed.
class NotificationsPaginationFooter extends StatelessWidget {
  const NotificationsPaginationFooter({
    super.key,
    required this.hasError,
    required this.onRetry,
  });

  final bool hasError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: hasError
          ? TextButton(
              onPressed: onRetry,
              child: Text(
                context.tr(LocaleKeys.retry),
                style: const TextStyle(color: AppColors.mainColor),
              ),
            )
          : const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
    );
  }
}
