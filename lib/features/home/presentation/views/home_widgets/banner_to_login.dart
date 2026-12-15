import 'package:by3ly/core/shared_widgets/custom_button.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/addAdvertisements/presentation/views/add_new_ad_view.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:page_transition/page_transition.dart';

/// Full-width "post your ad" banner: title, description, a "join now" button
/// and a small product collage. Every size is derived from the banner width
/// (and clamped), so it never overflows on any phone.
class BannerToLogin extends StatelessWidget {
  const BannerToLogin({super.key});

  Future<void> _openAddAd(BuildContext context) async {
    // Guests are asked to log in before posting an ad.
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        child: const AddNewAdView(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 105.h),
      decoration: const BoxDecoration(color: AppColors.mainColor),
      // Keeps the corner decorations inside the banner on every size.
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          const PositionedDirectional(
            top: 0,
            end: 0,
            child: _Decoration(AppImages.joinBannerDecorTop),
          ),
          const PositionedDirectional(
            bottom: 0,
            start: 0,
            child: _Decoration(AppImages.joinBannerDecorBottom),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                final isVeryNarrow = maxW < 300;
                final titleFont = (maxW * 0.034).clamp(11.0, 15.0);

                return Row(
                  children: [
                    // Text + button take the flexible space.
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _BannerText(
                            LocaleKeys.bannerTitle.tr(),
                            fontSize: titleFont,
                            maxLines: 2,
                          ),
                          SizedBox(height: 2.h),
                          _BannerText(
                            LocaleKeys.bannerDescription.tr(),
                            fontSize: titleFont * 0.92,
                            maxLines: 3,
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: 8.h),
                          CustomButton(
                            borderColor: AppColors.whiteColor,
                            btnColor: AppColors.whiteColor,
                            width: (maxW * 0.28).clamp(80.0, 130.0),
                            height: isVeryNarrow ? 24.0 : 28.0,
                            radius: 8.r,
                            btnText: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                LocaleKeys.joinNow.tr(),
                                maxLines: 1,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: (maxW * 0.028).clamp(9.0, 12.0),
                                  color: AppColors.mainColor,
                                ),
                              ),
                            ),
                            onPressed: () => _openAddAd(context),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      flex: maxW < 360 ? 4 : 5,
                      child: _ProductCollage(
                        size: (maxW * 0.105).clamp(26.0, 52.0),
                        gap: (maxW * 0.02).clamp(4.0, 10.0),
                        // The fifth image is dropped on very narrow screens.
                        count: isVeryNarrow ? 4 : 5,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Decoration extends StatelessWidget {
  const _Decoration(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(asset, width: 70.w, height: 55.h);
  }
}

class _BannerText extends StatelessWidget {
  const _BannerText(
    this.text, {
    required this.fontSize,
    required this.maxLines,
    this.fontWeight = FontWeight.w600,
  });

  final String text;
  final double fontSize;
  final int maxLines;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: fontWeight,
        fontSize: fontSize,
        color: AppColors.whiteColor,
        height: 1.3,
      ),
    );
  }
}

/// Two rows of product thumbnails (2 on top, the rest below). Rows follow
/// the text direction automatically.
class _ProductCollage extends StatelessWidget {
  const _ProductCollage({
    required this.size,
    required this.gap,
    required this.count,
  });

  final double size;
  final double gap;
  final int count;

  Widget _row(Iterable<String> assets) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        for (final asset in assets)
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: Image.asset(
              asset,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final assets = AppImages.joinBannerProducts.take(count);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: gap,
      children: [_row(assets.take(2)), _row(assets.skip(2))],
    );
  }
}
