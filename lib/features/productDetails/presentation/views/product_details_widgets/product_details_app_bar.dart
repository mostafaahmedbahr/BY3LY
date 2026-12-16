import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/fav_heart_button.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'product_owner_menu.dart';

/// Brand-gradient app bar of the details page: favourite (other people's
/// ads only), share and, for the seller's own ad, the pause / resume menu.
class ProductDetailsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ProductDetailsAppBar({
    super.key,
    required this.productId,
    required this.title,
    required this.isFavourite,
    required this.isOwner,
    required this.isPaused,
    required this.isBusy,
    required this.onShare,
    required this.onTogglePause,
  });

  final int productId;
  final String title;
  final bool isFavourite;
  final bool isOwner;
  final bool isPaused;

  /// Shows a thin progress bar under the app bar.
  final bool isBusy;
  final VoidCallback onShare;
  final VoidCallback onTogglePause;

  static const double _progressHeight = 3;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (isBusy ? _progressHeight : 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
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
      bottom: isBusy
          ? const PreferredSize(
              preferredSize: Size.fromHeight(_progressHeight),
              child: LinearProgressIndicator(
                minHeight: _progressHeight,
                color: AppColors.yellowColor,
                backgroundColor: Colors.transparent,
              ),
            )
          : null,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      actions: [
        if (!isOwner) _FavouriteAction(productId, isFavourite),
        IconButton(
          tooltip: context.tr(LocaleKeys.share),
          onPressed: onShare,
          icon: const Icon(Icons.share_rounded, color: Colors.white),
        ),
        if (isOwner)
          ProductOwnerMenu(isPaused: isPaused, onSelected: onTogglePause)
        else
          const SizedBox(width: 4),
      ],
    );
  }
}

class _FavouriteAction extends StatelessWidget {
  const _FavouriteAction(this.productId, this.isFavourite);

  final int productId;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 36,
      margin: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        color: context.colors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.border, width: 1.2),
      ),
      child: Center(
        child: FavHeartButton(
          productId: productId,
          initialIsFavourite: isFavourite,
          withBackground: false,
          iconSize: 20,
          favIconColor: AppColors.redColor,
        ),
      ),
    );
  }
}
