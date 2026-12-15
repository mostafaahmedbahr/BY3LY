import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:page_transition/page_transition.dart';

import '../../../data/models/home_model.dart';
import '../all_products_view.dart';
import 'home_product_card.dart';
import 'section_header.dart';

/// Ads section: title + horizontal scroll of product cards (same card as
/// best-view and latest). "See all" opens the full page.
class HomeAdsStrip extends StatelessWidget {
  const HomeAdsStrip({super.key, required this.ads});

  final List<HomeProduct> ads;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        children: [
          SectionHeader(
            title: context.tr(LocaleKeys.ads),
            actionLabel: context.tr(LocaleKeys.seeAll),
            onAction: () => Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.fade,
                child: AllProductsView.ads(ads: ads),
              ),
            ),
          ),
          SizedBox(
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: ads.length,
              separatorBuilder: (_, _) => Gap(12.w),
              itemBuilder: (context, index) => SizedBox(
                width: 165,
                child: HomeProductCard.ad(product: ads[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
