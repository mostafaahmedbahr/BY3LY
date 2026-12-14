import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../app_colors/app_colors.dart';

class AppStyles {
  const AppStyles._();

  // Getters, not finals: theme-aware colors must be read on every build.
  static TextStyle get textStyle20BoldGreen => TextStyle(
    color: AppColors.accent,
    fontWeight: FontWeight.bold,
    fontSize: 20.sp,
  );
  static const textStyle14W500White = TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: Colors.white,
  );
  static TextStyle get textStyle14W500Gray => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static TextStyle get textStyle10W400Gray => TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 10,
    color: AppColors.textSecondary,
  );

  static TextStyle get textStyle10W400Green => TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 10,
    color: AppColors.accent,
  );

  static TextStyle get textStyle14W500Black => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: AppColors.text,
  );

  static TextStyle get textStyle16W500Black => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 16,
    color: AppColors.text,
  );

  static TextStyle get textStyle12W600Gary => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.textSecondary,
  );

  static TextStyle get textStyle16W600Black => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: AppColors.text,
  );
}
