import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Gradient app bar with the grid badge and the screen title.
class AllCategoriesAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const AllCategoriesAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: context.colors.surface,
      elevation: 0,
      titleSpacing: 0,
      surfaceTintColor: AppColors.mainColor,
      iconTheme: const IconThemeData(color: Colors.white),
      // Container (not a bare DecoratedBox) so the gradient fills the bar:
      // a childless DecoratedBox sizes to zero and the white title vanishes
      // on the light theme's white app bar.
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.darkMainColor,
              AppColors.mainColor,
              AppColors.secondColor,
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
      ),
      title: Row(
        children: [
          const _TitleBadge(),
          const SizedBox(width: 10),
          Text(
            context.tr(LocaleKeys.allCategoriesTitle),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBadge extends StatelessWidget {
  const _TitleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      width: 34,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 18),
    );
  }
}
