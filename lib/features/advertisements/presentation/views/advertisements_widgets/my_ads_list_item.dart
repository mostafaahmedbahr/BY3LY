import 'package:by3ly/core/shared_widgets/price_text.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import 'ad_action_buttons.dart';
import 'ad_actions.dart';
import 'ad_options_sheet.dart';
import 'ad_stats_strip.dart';
import 'ad_status_widgets.dart';

/// Card of one of the seller's ads. Tapping opens the details page.
///
/// Action results (toasts, refresh) are handled once by the page body,
/// not per card.
class MyAdsListItem extends StatelessWidget {
  const MyAdsListItem({super.key, required this.ad});

  final Ads ad;

  Future<void> _openDetails(BuildContext context) async {
    if (await AdActions.openDetails(context, ad) && context.mounted) {
      context.read<AdvertisementsCubit>().fetchMyAds();
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openDetails(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: context.colors.surface,
          border: Border.all(color: context.colors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    CustomNetWorkImage(
                      imageUrl: ad.image ?? '',
                      raduis: 14,
                      fit: BoxFit.cover,
                      width: 104,
                      height: 118,
                    ),
                    AdImageStatusOverlay(isActive: ad.isActive),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(child: _AdCardInfo(ad: ad)),
              ],
            ),
            const SizedBox(height: 12),
            AdStatsStrip.forAd(ad),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AdOptionsButton(
                    ad: ad,
                    onTap: () => showAdOptionsSheet(context, ad),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: AdDeleteButton(ad: ad)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Name, badges, location, type/model, price and views next to the image.
class _AdCardInfo extends StatelessWidget {
  const _AdCardInfo({required this.ad});

  final Ads ad;

  @override
  Widget build(BuildContext context) {
    final featured = isFeatured(ad.status);
    final secondary = TextStyle(
      fontSize: 11,
      color: context.colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ad.name ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: context.colors.text,
          ),
        ),
        if (ad.isUrgent == true || featured) ...[
          const SizedBox(height: 6),
          ProductBadges(
            isUrgent: ad.isUrgent == true,
            featured: featured,
            elevated: false,
          ),
        ],
        const SizedBox(height: 4),
        Row(
          children: [
            SvgPicture.asset(AppImages.location, width: 13, height: 13),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                ad.locationText ?? context.tr(LocaleKeys.noLocation),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          ad.typeAndModel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: secondary,
        ),
        const SizedBox(height: 6),
        PriceText(
          price: ad.price,
          salePrice: salePriceOf(ad.price, ad.finalPrice, ad.discount),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: context.colors.text,
          ),
        ),
        if ((ad.views ?? 0) > 0) ...[
          const SizedBox(height: 4),
          ProductViewsLabel(views: ad.views),
        ],
      ],
    );
  }
}
