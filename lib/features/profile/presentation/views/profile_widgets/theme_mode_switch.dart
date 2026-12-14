import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_theme.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'compact_settings_tile.dart';

/// Settings row with an animated light/dark switch.
class ThemeModeSwitch extends StatelessWidget {
  const ThemeModeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeSwitcher.withTheme(
      builder: (context, switcher, theme) {
        final isDark = theme.brightness == Brightness.dark;
        return CompactSettingsTile(
          title: context.tr(LocaleKeys.theme),
          iconData: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          trailing: CupertinoSwitch(
            activeTrackColor: AppColors.mainColor,
            value: isDark,
            onChanged: (dark) => switcher.changeTheme(
              theme: dark ? AppThemes.dark : AppThemes.light,
              isReversed: !dark,
              onAnimationFinish: () => AppThemes.save(dark),
            ),
          ),
        );
      },
    );
  }
}
