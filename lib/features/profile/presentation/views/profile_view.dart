import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter/material.dart';

import 'profile_widgets/profile_app_bar.dart';
import 'profile_widgets/profile_view_body.dart';

/// Account tab. Expects the app-wide [ProfileCubit] above it.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Light grey page so the white section cards stand out.
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? context.colors.background
          : AppColors.grey2Color,
      appBar: const ProfileAppBar(),
      body: GuestGuard.isGuest
          ? const GuestPlaceholder()
          : const ProfileViewBody(),
    );
  }
}
