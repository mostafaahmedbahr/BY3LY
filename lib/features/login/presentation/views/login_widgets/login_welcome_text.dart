import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

/// Welcome copy above the form: the greeting with the brand name, then the
/// tagline.
class LoginWelcomeText extends StatelessWidget {
  const LoginWelcomeText({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.tr(LocaleKeys.loginMsg1),
              style: AppStyles.textStyle16W600Black(context),
            ),
            Gap(5.w),
            Text(
              context.tr(LocaleKeys.appName),
              style: AppStyles.textStyle20BoldGreen(context),
            ),
          ],
        ),
        Gap(8.h),
        Text(
          context.tr(LocaleKeys.loginMsg2),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colors.textSecondary, fontSize: 12.5),
        ),
      ],
    );
  }
}
