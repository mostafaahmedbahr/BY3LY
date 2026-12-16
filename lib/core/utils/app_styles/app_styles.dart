import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../app_theme/app_palette.dart';

class AppStyles {
  const AppStyles._();

  // Theme-aware styles take the context to read the active palette.
  static TextStyle textStyle20BoldGreen(BuildContext context) => TextStyle(
    color: context.colors.accent,
    fontWeight: FontWeight.bold,
    fontSize: 20.sp,
  );
  static const textStyle14W500White = TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: Colors.white,
  );
  static TextStyle textStyle14W500Gray(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: context.colors.textSecondary,
  );

  static TextStyle textStyle10W400Gray(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 10,
    color: context.colors.textSecondary,
  );

  static TextStyle textStyle10W400Green(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 10,
    color: context.colors.accent,
  );

  static TextStyle textStyle14W500Black(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: context.colors.text,
  );

  static TextStyle textStyle16W500Black(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 16,
    color: context.colors.text,
  );

  static TextStyle textStyle12W600Gary(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: context.colors.textSecondary,
  );

  static TextStyle textStyle16W600Black(BuildContext context) => TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: context.colors.text,
  );
}
