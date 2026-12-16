import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flashy_tab_bar2/flashy_tab_bar2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'chat_tab_icon.dart';

class LayoutBottomNavBar extends StatelessWidget {
  const LayoutBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = isDarkMode
        ? context.colors.textSecondary
        : AppColors.mainColor;

    // Order must match the indexes in LayoutTab.
    FlashyTabBarItem item(Widget icon, String titleKey) => FlashyTabBarItem(
      activeColor: context.colors.accent,
      inactiveColor: inactiveColor,
      icon: icon,
      title: Text(context.tr(titleKey)),
    );

    return FlashyTabBar(
      selectedIndex: selectedIndex,
      backgroundColor: context.colors.surface,
      showElevation: true,
      onItemSelected: onItemSelected,
      items: [
        item(const Icon(Icons.home_filled), LocaleKeys.home),
        item(const ChatTabIcon(), LocaleKeys.chat),
        item(const Icon(CupertinoIcons.search), LocaleKeys.search),
        item(const Icon(CupertinoIcons.square_list), LocaleKeys.ads),
        item(const Icon(CupertinoIcons.person), LocaleKeys.account),
      ],
    );
  }
}
