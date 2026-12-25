import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:flutter/material.dart';

import '../../../data/models/all_sub_categories_products_model.dart';

class AllSubCategoriesProductsListItem extends StatelessWidget {
  const AllSubCategoriesProductsListItem({super.key, required this.product});

  final SubCategoryProduct product;

  @override
  Widget build(BuildContext context) {
    return ProductGridCard(
      imageUrl: product.image ?? '',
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
      date: product.createdAt,
      rating: product.rate,
      productId: product.id,
      initialIsFavourite: product.isFavourite,
      isUrgent: product.isUrgent,
      featured: isFeatured(product.status),
      views: product.views,
      onTap: () => context.pushNamed(
        Routes.productDetailsView,
        arguments: {'type': 'home', 'productId': product.id ?? 0},
      ),
    );
  }
}
