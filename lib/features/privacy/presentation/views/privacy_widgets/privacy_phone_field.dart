import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The contact phone input.
class PrivacyPhoneField extends StatelessWidget {
  const PrivacyPhoneField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      hintText: context.tr(LocaleKeys.enterNewPhoneNumber),
      fillColor: context.colors.surface,
      radius: 14,
      prefixIcon: const Icon(
        Icons.phone_rounded,
        size: 20,
        color: AppColors.mainColor,
      ),
    );
  }
}
