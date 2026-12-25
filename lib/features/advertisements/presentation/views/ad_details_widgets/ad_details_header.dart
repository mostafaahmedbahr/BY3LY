import 'package:by3ly/core/shared_widgets/price_text.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data/models/my_ads_data_model.dart';

/// Title, badges, price with rating, then location and date.
class AdDetailsHeader extends StatelessWidget {
  const AdDetailsHeader({super.key, required this.ad});

  final Ads ad;

  @override
  Widget build(BuildContext context) {
    final featured = isFeatured(ad.status);
    final views = ad.views ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ad.name ?? '',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: context.colors.text,
          ),
        ),
        if (ad.isUrgent == true || featured || views > 0) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ProductBadges(
                isUrgent: ad.isUrgent == true,
                featured: featured,
                elevated: false,
              ),
              ProductViewsLabel(views: ad.views, fontSize: 12),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: PriceText(
                price: ad.price,
                salePrice: salePriceOf(ad.price, ad.finalPrice, ad.discount),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.mainColor,
                ),
              ),
            ),
            if (ad.rate != null) _RatingChip(rate: ad.rate!),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SvgPicture.asset(AppImages.location, width: 14, height: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                ad.locationText ?? context.tr(LocaleKeys.noLocation),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            Text(
              ad.createdAt ?? '',
              style: TextStyle(
                fontSize: 11,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.rate});

  final int rate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xffFFF8E6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 15,
            color: AppColors.yellowColor,
          ),
          const SizedBox(width: 3),
          Text(
            '$rate',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.darkMainColor,
            ),
          ),
        ],
      ),
    );
  }
}
