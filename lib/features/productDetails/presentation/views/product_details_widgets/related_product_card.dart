import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:flutter/material.dart';

import '../../../data/models/product_details_model.dart';

/// A related product as a grid card; tapping it opens that product.
class RelatedProductCard extends StatelessWidget {
  const RelatedProductCard({
    super.key,
    required this.item,
    this.imageHeight = 120,
  });

  final RelatedProduct item;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return ProductGridCard(
      imageUrl: item.image ?? '',
      title: item.name ?? '',
      location: item.location?.toString(),
      type: item.type,
      model: item.model,
      price: item.price,
      salePrice: salePriceOf(item.price, item.finalPrice, item.discount),
      date: item.createdAt,
      rating: item.rate,
      productId: item.id,
      initialIsFavourite: item.isFavourite == true,
      isUrgent: item.isUrgent == true,
      featured: isFeatured(item.status),
      views: item.views,
      imageHeight: imageHeight,
      onTap: () => context.pushNamed(
        Routes.productDetailsView,
        arguments: {'type': 'home', 'productId': item.id ?? 0},
      ),
    );
  }
}
