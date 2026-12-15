import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:flutter/material.dart';

/// White logo in a soft gradient container with a small glow.
class BrandLogoHeader extends StatelessWidget {
  const BrandLogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      width: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.mainColor,
            AppColors.secondColor,
            AppColors.buttonColor,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainColor.withValues(alpha: 0.4),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(AppImages.logo2, fit: BoxFit.cover),
      ),
    );
  }
}
