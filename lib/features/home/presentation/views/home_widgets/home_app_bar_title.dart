import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

/// Logo + app name. The actions (location pill + bell) can leave the title
/// very little width on narrow phones / large font scale, so it adapts:
/// logo + name → logo only → logo scaled down. Never overflows.
class HomeAppBarTitle extends StatelessWidget {
  const HomeAppBarTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final logoWidth = 34.w;
        final maxWidth = constraints.maxWidth;
        const logo = _Logo();

        // Not even room for the logo → shrink it to fit.
        if (maxWidth < logoWidth) {
          return const Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(fit: BoxFit.scaleDown, child: logo),
          );
        }

        // Room for the logo but not a readable name → logo only.
        if (maxWidth < logoWidth + 12.w + 40.w) return logo;

        return Row(
          children: [
            logo,
            Gap(12.w),
            Flexible(
              child: Text(
                context.tr(LocaleKeys.appName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.colors.accent,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.h,
      decoration: BoxDecoration(
        color: context.colors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppImages.healthiconsMarket,
        width: 22.w,
        height: 22.h,
      ),
    );
  }
}
