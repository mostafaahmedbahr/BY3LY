import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'logout_dialog.dart';

/// Red outlined "Sign out" button; asks for confirmation first.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showLogoutDialog(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.redColor.withValues(alpha: 0.35),
            ),
            color: AppColors.redColor.withValues(alpha: 0.06),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                AppImages.logout,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(
                  AppColors.redColor,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.tr(LocaleKeys.signOut),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.redColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
