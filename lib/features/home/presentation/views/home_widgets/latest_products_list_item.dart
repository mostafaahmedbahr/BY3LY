import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/features/home/data/models/home_model.dart';
import 'package:flutter/material.dart';

class LatestProductsListItem extends StatelessWidget {
  const LatestProductsListItem({super.key, required this.latest});

  final Latest latest;

  @override
  Widget build(BuildContext context) {
    return ProductGridCard(
      imageUrl: latest.image ?? '',
      title: latest.name ?? '',
      location: latest.location,
      type: latest.type,
      model: latest.model,
      price: latest.price,
      date: latest.createdAt,
      rating: latest.rate,
      productId: latest.id,
      initialIsFavourite: latest.isFavourite == true,
      isUrgent: latest.isUrgent == true,
      featured: isFeatured(latest.status),
      views: latest.reviewsCount,
      onTap: () {
        context.pushNamed(
          Routes.productDetailsView,
          arguments: {"type": "home", "productId": latest.id ?? 0},
        );
      },
    );
  }
}
