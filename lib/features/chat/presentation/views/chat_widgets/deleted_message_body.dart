import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';

/// Placeholder shown inside a bubble whose message was deleted.
class DeletedMessageBody extends StatelessWidget {
  const DeletedMessageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.redColor.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.redColor.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.block_rounded, size: 16, color: AppColors.redColor),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.tr(LocaleKeys.deletedMessage),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: AppColors.redColor.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
