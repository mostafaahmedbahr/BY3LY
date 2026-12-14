import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_nav/new_app_nav.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../updateProfile/presentation/views/update_profile_data_view.dart';

void openEditProfile(BuildContext context) {
  NewAppNav.customNavigator(
    context: context,
    screen: const UpdateProfileDataView(),
  );
}

/// "Change" pill that opens the edit-profile screen.
class ProfileEditButton extends StatelessWidget {
  const ProfileEditButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openEditProfile(context),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.mainColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit_rounded,
              size: 13,
              color: AppColors.mainColor,
            ),
            const SizedBox(width: 5),
            Text(
              context.tr(LocaleKeys.change),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.mainColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
