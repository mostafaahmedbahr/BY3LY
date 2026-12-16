import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'home_app_bar_title.dart';
import 'home_location_chip.dart';
import 'home_notifications_button.dart';

/// Premium home app bar: marketplace logo, location pill and
/// the notifications bell with an unread badge.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Size get preferredSize => Size.fromHeight(70.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 70.h,
      backgroundColor: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      centerTitle: false,
      titleSpacing: 16.w,
      // Chic & clean — soft bottom divider.
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border(
            bottom: BorderSide(
              color: context.colors.border.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
      title: const HomeAppBarTitle(),
      actions: const [HomeLocationChip(), HomeNotificationsButton()],
    );
  }
}
