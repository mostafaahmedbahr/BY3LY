import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// One-line hint used when a search query matches nothing.
class FavNoResults extends StatelessWidget {
  const FavNoResults({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.tr(LocaleKeys.noResults),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
      ),
    );
  }
}

/// Empty state for an account with no saved favourites: a soft heart hero.
class FavEmptyView extends StatelessWidget {
  const FavEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.redColor.withValues(alpha: 0.08),
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 44,
                color: AppColors.redColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.tr(LocaleKeys.favEmptyTitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(LocaleKeys.favEmptySubtitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
