import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:flutter/material.dart';

import '../../../data/models/home_model.dart';

/// Product card used by every home section and its "see all" page.
class HomeProductCard extends StatelessWidget {
  const HomeProductCard({super.key, required this.product})
    : preferGallery = false,
      imageHeight = 120;

  /// Ads show the first `images[]` entry on a slightly shorter image.
  const HomeProductCard.ad({super.key, required this.product})
    : preferGallery = true,
      imageHeight = 110;

  final HomeProduct product;

  /// Use the `images[]` gallery before the single `image` field.
  final bool preferGallery;
  final double imageHeight;

  String get _imageUrl {
    if (!preferGallery) return product.image ?? '';
    final urls = product.galleryUrls;
    return urls.isEmpty ? '' : urls.first;
  }

  @override
  Widget build(BuildContext context) {
    return ProductGridCard(
      imageUrl: _imageUrl,
      title: product.name ?? '',
      location: product.location,
      type: product.type,
      model: product.model,
      price: product.price,
      salePrice: salePriceOf(
        product.price,
        product.finalPrice,
        product.discount,
      ),
      date: product.createdAt ?? product.date,
      rating: product.rate,
      productId: product.id,
      initialIsFavourite: product.isFavourite == true,
      isUrgent: product.isUrgent == true,
      featured: isFeatured(product.status),
      views: product.reviewsCount,
      imageHeight: imageHeight,
      onTap: () => context.pushNamed(
        Routes.productDetailsView,
        arguments: {"type": "home", "productId": product.id ?? 0},
      ),
    );
  }
}
