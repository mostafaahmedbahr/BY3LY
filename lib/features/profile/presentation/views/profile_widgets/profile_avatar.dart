import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import 'profile_edit_button.dart';

/// Round profile picture with a camera badge. Tapping it opens the edit
/// screen, where a new picture is picked and saved.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.imageUrl});

  final String? imageUrl;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openEditProfile(context),
      customBorder: const CircleBorder(),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            height: _size,
            width: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.surfaceVariant,
              border: Border.all(color: context.colors.surfaceVariant),
            ),
            child: ClipOval(
              child: CustomNetWorkImage(
                imageUrl: imageUrl ?? '',
                raduis: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: AppColors.mainColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.camera_alt,
              size: 11,
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
  }
}
