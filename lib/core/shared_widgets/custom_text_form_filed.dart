import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// App-styled [TextFormField] with theme-aware fill, borders and hint.
class CustomTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final bool? obscureText;
  final Widget? icon;
  final Widget? prefixIcon;
  final Widget? prefix;
  final Widget? suffixIcon;
  final void Function()? onPressed;
  final void Function(String)? onChanged;
  final String? hintText;
  final String? labelText;
  final int? maxLines;
  final double? radius;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool? readOnly;
  final Color? fillColor;
  final Color? borderColor;
  final Color? hintColor;
  final int? maxLength;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final void Function()? onTap;

  const CustomTextFormField({
    super.key,
    this.controller,
    this.obscureText,
    this.icon,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.onPressed,
    this.onChanged,
    this.hintText,
    this.labelText,
    this.maxLines,
    this.keyboardType,
    this.validator,
    this.readOnly,
    this.maxLength,
    this.fillColor,
    this.borderColor,
    this.hintColor,
    this.radius = 10.0,
    this.onFieldSubmitted,
    this.focusNode,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveFillColor = fillColor ?? context.colors.surface;
    // Text color follows the fill, so custom fills stay readable.
    final textColor =
        ThemeData.estimateBrightnessForColor(effectiveFillColor) ==
            Brightness.dark
        ? AppColors.whiteColor
        : AppColors.blackColor;
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius ?? 10),
      borderSide: BorderSide(color: color),
    );
    return TextFormField(
      maxLength: maxLength,
      style: TextStyle(color: textColor),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: controller,
      obscureText: obscureText ?? false,
      readOnly: readOnly ?? false,
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType ?? TextInputType.text,
      onChanged: onChanged,
      validator: validator,
      focusNode: focusNode,
      onTap: onTap,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(color: context.colors.accent),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 15,
        ),
        prefixIcon: prefixIcon == null
            ? null
            : Padding(padding: EdgeInsets.all(8.0.r), child: prefixIcon),
        prefix: prefix,
        icon: icon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: effectiveFillColor,
        border: outline(borderColor ?? context.colors.border),
        enabledBorder: outline(borderColor ?? context.colors.border),
        focusedBorder: outline(borderColor ?? context.colors.accent),
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          color: hintColor ?? context.colors.textSecondary,
        ),
      ),
    );
  }
}
