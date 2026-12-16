import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_args.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import '../../../data/models/all_sub_categories_model.dart';

/// Sub-section card: picture with the products count, name and an arrow,
/// or a lock when the section is unavailable.
class SubCategoryCard extends StatelessWidget {
  const SubCategoryCard({super.key, required this.subCategory});

  final SubCategory subCategory;

  /// Corner radius, shared with the loading skeleton.
  static double radius() => 22.r;

  bool get _locked => !subCategory.isAvailable;

  /// "Available soon" when locked, "no products" when empty, else an
  /// invitation to open the section.
  String get _subtitleKey {
    if (_locked) return LocaleKeys.categoryUnavailableTitle;
    if (!subCategory.hasProducts) return LocaleKeys.noProductsInSection;
    return LocaleKeys.discoverProducts;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius()),
        onTap: () => _open(context),
        child: Ink(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(radius()),
            border: Border.all(
              color: context.colors.border.withValues(alpha: 0.6),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.mainColor.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(9.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _CardImage(
                    image: subCategory.image,
                    productsCount: subCategory.productsCount,
                    locked: _locked,
                  ),
                ),
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: _CardTitle(
                    name: subCategory.name ?? '',
                    locked: _locked,
                  ),
                ),
                SizedBox(height: 5.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text(
                    context.tr(_subtitleKey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: context.colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 5.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    if (_locked) {
      showCategoryUnavailableDialog(context);
      return;
    }
    if (!subCategory.hasProducts) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.tr(LocaleKeys.noProductsInSection)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    final id = subCategory.id;
    if (id == null) return;
    context.pushNamed(
      Routes.allSubCategoriesProductsView,
      arguments: AllSubCategoriesProductsArgs(
        subCategoryId: id,
        subCategoryName: subCategory.name ?? '',
      ),
    );
  }
}

class _CardImage extends StatelessWidget {
  const _CardImage({
    required this.image,
    required this.productsCount,
    required this.locked,
  });

  final String? image;
  final int productsCount;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final radius = 17.r;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomNetWorkImage(
            imageUrl: image ?? '',
            raduis: radius,
            fit: BoxFit.cover,
            errorWidget: _ImageBackdrop(
              child: Icon(
                Icons.category_rounded,
                size: 45.sp,
                color: AppColors.mainColor,
              ),
            ),
          ),
        ),
        Positioned(
          top: 9.h,
          right: 9.w,
          child: _CountBadge(count: productsCount),
        ),
        if (locked) CategoryLockOverlay(radius: radius),
      ],
    );
  }
}

class _ImageBackdrop extends StatelessWidget {
  const _ImageBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.mainColor.withValues(alpha: 0.07),
      child: Center(child: child),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 12.sp,
            color: AppColors.mainColor,
          ),
          SizedBox(width: 4.w),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              // The badge is always white, so the text stays dark in both
              // themes.
              color: AppColors.darkBackgroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.name, required this.locked});

  final String name;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: context.colors.text,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Icon(
          // arrow_forward_ios_rounded mirrors itself in RTL.
          locked ? Icons.lock_outline_rounded : Icons.arrow_forward_ios_rounded,
          size: 12,
          color: AppColors.mainColor,
        ),
      ],
    );
  }
}
