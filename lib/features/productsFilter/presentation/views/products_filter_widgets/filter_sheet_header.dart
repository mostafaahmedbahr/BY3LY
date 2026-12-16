import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Drag handle, title with the live selection count and "clear all".
class FilterSheetHeader extends StatelessWidget {
  const FilterSheetHeader({
    super.key,
    required this.activeCount,
    required this.onClearAll,
  });

  final int activeCount;

  /// Null disables the button (nothing selected).
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    final filterLabel = context.tr(LocaleKeys.filter);
    return Column(
      children: [
        Center(
          child: Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: context.colors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppColors.mainColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: AppColors.mainColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filterLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.colors.text,
                    ),
                  ),
                  Text(
                    activeCount == 0
                        ? context.tr(LocaleKeys.all)
                        : '$activeCount $filterLabel',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: onClearAll,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(context.tr(LocaleKeys.clearAll)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.redColor,
                disabledForegroundColor: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
