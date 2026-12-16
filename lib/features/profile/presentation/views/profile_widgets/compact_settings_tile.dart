import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 48-high settings row: tinted icon box, title, then [trailing] or an arrow.
class CompactSettingsTile extends StatelessWidget {
  const CompactSettingsTile({
    super.key,
    required this.title,
    this.onTap,
    this.iconData,
    this.imagePath,
    this.tintColor,
    this.trailing,
  });

  final String title;
  final VoidCallback? onTap;

  /// The icon: [imagePath] (svg or png asset) wins over [iconData].
  final IconData? iconData;
  final String? imagePath;

  /// Icon color; the brand green by default.
  final Color? tintColor;

  /// Replaces the arrow, e.g. with a switch.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SettingsIconBox(
                  iconData: iconData,
                  imagePath: imagePath,
                  tintColor: tintColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: settingsTitleStyle(context),
                  ),
                ),
                trailing ??
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.colors.textSecondary,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes the context: the color must follow the current theme.
TextStyle settingsTitleStyle(BuildContext context) =>
    AppStyles.textStyle14W500Black(
      context,
    ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w600);

/// 36×36 tinted square holding a settings icon; white in dark mode.
class SettingsIconBox extends StatelessWidget {
  const SettingsIconBox({
    super.key,
    this.iconData,
    this.imagePath,
    this.tintColor,
  });

  final IconData? iconData;
  final String? imagePath;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark
        ? AppColors.whiteColor
        : tintColor ?? AppColors.mainColor;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.mainColor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: _icon(color),
    );
  }

  Widget _icon(Color color) {
    final path = imagePath;
    if (path == null || path.isEmpty) {
      return Icon(iconData ?? Icons.settings_rounded, size: 19, color: color);
    }
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: 19,
        height: 19,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    return Image.asset(path, width: 19, height: 19, color: color);
  }
}

/// Thin line between the rows of a settings card.
class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.7,
      indent: 60,
      endIndent: 12,
      color: context.colors.border,
    );
  }
}
