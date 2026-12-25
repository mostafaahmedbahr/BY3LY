import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/features/search/data/models/all_products_search_model.dart';
import 'package:flutter/material.dart';

class SearchItemWidget extends StatelessWidget {
  const SearchItemWidget({super.key, required this.product});
  final Products product;
  @override
  Widget build(BuildContext context) {
    return ProductRowCard(
      imageUrl: product.image ?? '',
      title: product.name ?? '',
      location: product.location?.toString(),
      type: product.type,
      model: product.model,
      price: product.price,
      salePrice: salePriceOf(
        product.price,
        product.finalPrice,
        product.discount,
      ),
      date: product.createdAt,
      rating: product.rate,
      productId: product.id,
      initialIsFavourite: product.isFavourite == true,
      isUrgent: product.isUrgent == true,
      featured: isFeatured(product.status),
      views: product.views,
      onTap: () {
        context.pushNamed(
          Routes.productDetailsView,
          arguments: {"type": "home", "productId": product.id ?? 0},
        );
      },
    );
  }
}
