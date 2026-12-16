import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Main category card: picture, name, sub-category count and an arrow, or a
/// lock when the category is unavailable.
class CategoryListTile extends StatelessWidget {
  const CategoryListTile({
    super.key,
    required this.title,
    required this.onTap,
    this.image,
    this.subtitle,
    this.locked = false,
  });

  final String title;
  final String? image;
  final String? subtitle;
  final bool locked;
  final VoidCallback onTap;

  /// Card height and corner radius, shared with the loading skeleton.
  static double height() => 105.h;
  static double radius() => 20.r;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius()),
        child: Ink(
          height: height(),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(radius()),
            border: Border.all(
              color: AppColors.mainColor.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                _CategoryImage(image: image, locked: locked),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: context.colors.text,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 9.h),
                        _SubtitleChip(text: subtitle!),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                if (locked)
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18.sp,
                    color: context.colors.textSecondary,
                  )
                else
                  const _ArrowCircle(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryImage extends StatelessWidget {
  const _CategoryImage({required this.image, required this.locked});

  final String? image;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final width = 82.w;
    final height = 78.h;
    final radius = 15.r;
    final url = image;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            width: width,
            height: height,
            child: url != null && url.isNotEmpty
                ? CustomNetWorkImage(
                    imageUrl: url,
                    height: height,
                    width: width,
                    raduis: radius,
                    fit: BoxFit.cover,
                  )
                : ColoredBox(
                    color: AppColors.mainColor.withValues(alpha: 0.09),
                    child: Center(
                      child: Icon(
                        Icons.category_rounded,
                        size: 34.sp,
                        color: isDark
                            ? AppColors.whiteColor
                            : AppColors.mainColor,
                      ),
                    ),
                  ),
          ),
        ),
        if (locked) CategoryLockOverlay(radius: radius, iconSize: 22),
      ],
    );
  }
}

class _SubtitleChip extends StatelessWidget {
  const _SubtitleChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.mainColor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.grid_view_rounded,
            color: AppColors.mainColor,
            size: 13.sp,
          ),
          SizedBox(width: 5.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.mainColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowCircle extends StatelessWidget {
  const _ArrowCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34.r,
      width: 34.r,
      decoration: BoxDecoration(
        color: AppColors.mainColor.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      // arrow_forward_ios_rounded mirrors itself in RTL.
      child: Icon(
        Icons.arrow_forward_ios_rounded,
        color: AppColors.mainColor,
        size: 14.sp,
      ),
    );
  }
}
