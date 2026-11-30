import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/features/home/data/models/home_model.dart';
import 'package:flutter/material.dart';

/// Ads are real products, so they use the exact same card as best-view /
/// latest. Only the image source differs: the first usable ad image.
class AdsProductsListItem extends StatelessWidget {
  const AdsProductsListItem({super.key, required this.ad});

  final Ads ad;

  /// Usable image URLs: the `images[]` gallery first, then the single
  /// `image` field. Ads may have neither — the card then shows its fallback.
  static List<String> urlsOf(Ads ad) {
    final urls = <String>[
      for (final img in (ad.images ?? []))
        if ((img?.image?.trim().isNotEmpty ?? false)) img!.image!.trim(),
    ];
    if (urls.isEmpty) {
      final single = ad.image?.trim() ?? '';
      if (single.isNotEmpty) urls.add(single);
    }
    return urls;
  }

  @override
  Widget build(BuildContext context) {
    final urls = urlsOf(ad);
    return ProductGridCard(
      imageUrl: urls.isEmpty ? '' : urls.first,
      title: ad.name ?? '',
      location: ad.location,
      type: ad.type,
      model: ad.model,
      price: ad.price,
      date: ad.createdAt ?? ad.date,
      rating: ad.rate,
      productId: ad.id,
      initialIsFavourite: ad.isFavourite == true,
      isUrgent: ad.isUrgent == true,
      featured: isFeatured(ad.status),
      views: ad.reviewsCount,
      imageHeight: 110,
      onTap: () {
        context.pushNamed(
          Routes.productDetailsView,
          arguments: {"type": "home", "productId": ad.id ?? 0},
        );
      },
    );
  }
}
