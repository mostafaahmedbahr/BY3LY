import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Password input with a show/hide toggle.
class RegisterPasswordField extends StatelessWidget {
  const RegisterPasswordField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscure,
    required this.onToggle,
    required this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      keyboardType: TextInputType.visiblePassword,
      validator: validator,
      obscureText: obscure,
      hintText: hintText,
      prefixIcon: SvgPicture.asset(AppImages.lock),
      suffixIcon: IconButton(
        color: AppColors.textSecondary,
        icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
        onPressed: onToggle,
      ),
    );
  }
}
