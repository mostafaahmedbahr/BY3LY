import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Leading icon of the ad form's text fields.
class FormFieldIcon extends StatelessWidget {
  const FormFieldIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Icon(icon, color: AppColors.mainColor, size: 20),
    );
  }
}
