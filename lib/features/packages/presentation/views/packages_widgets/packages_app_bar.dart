import 'package:flutter/material.dart';

import '../../../../../core/utils/app_colors/app_colors.dart';

/// The gradient app bar of the packages and transfer pages.
class PackagesAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PackagesAppBar({
    super.key,
    required this.title,
    required this.icon,
    this.framedIcon = false,
  });

  final String title;
  final IconData icon;

  /// Draws the icon inside a translucent rounded badge.
  final bool framedIcon;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: framedIcon ? 0 : null,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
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
          if (framedIcon)
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            )
          else
            Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
