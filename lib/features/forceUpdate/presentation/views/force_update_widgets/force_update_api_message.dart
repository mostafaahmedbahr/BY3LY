import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:by3ly/core/utils/app_theme/app_theme_extension.dart';

/// Backend `update_message`, shown under the default text in a soft card.
class ForceUpdateApiMessage extends StatelessWidget {
  const ForceUpdateApiMessage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: context.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: context.appBorder.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14.sp,
          height: 1.6,
          fontWeight: FontWeight.w600,
          color: context.appText,
        ),
      ),
    );
  }
}
