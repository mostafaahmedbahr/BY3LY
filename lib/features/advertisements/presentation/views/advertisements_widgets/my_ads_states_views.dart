import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shown when the selected tab / search has no ads.
class MyAdsEmpty extends StatelessWidget {
  const MyAdsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 64,
              color: context.colors.border,
            ),
            const SizedBox(height: 12),
            Text(
              context.tr(LocaleKeys.noAds),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: context.colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Spinner shown under the list while the next page loads.
class MyAdsLoadingMore extends StatelessWidget {
  const MyAdsLoadingMore({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    );
  }
}

/// Error + retry shown under the list when the next page fails.
class MyAdsLoadMoreError extends StatelessWidget {
  const MyAdsLoadMoreError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.colors.textSecondary),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              context.tr(LocaleKeys.retry),
              style: const TextStyle(color: AppColors.mainColor),
            ),
          ),
        ],
      ),
    );
  }
}
