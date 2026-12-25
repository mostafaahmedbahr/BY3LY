import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/features/productSeller/data/models/product_seller_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

/// The seller's products as animated rows, 10px apart, or an empty-state
/// icon. A sliver, so the parent scroll view builds only the visible rows.
class SellerProductsList extends StatelessWidget {
  const SellerProductsList({super.key, required this.products});

  final List<SellerProduct> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Icon(
              Icons.inventory_2_outlined,
              size: 52,
              color: context.colors.border,
            ),
          ),
        ),
      );
    }

    return SliverList.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      // AnimationLimiter renders a RenderBox, so it wraps each row rather
      // than the sliver.
      itemBuilder: (context, index) => AnimationLimiter(
        child: AnimationConfiguration.staggeredList(
          position: index,
          duration: const Duration(milliseconds: 300),
          child: SlideAnimation(
            verticalOffset: 36,
            child: FadeInAnimation(
              child: _SellerProductRow(product: products[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _SellerProductRow extends StatelessWidget {
  const _SellerProductRow({required this.product});

  final SellerProduct product;

  @override
  Widget build(BuildContext context) {
    return ProductRowCard(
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
      productId: product.id,
      initialIsFavourite: product.isFavourite == true,
      isUrgent: product.isUrgent == true,
      featured: isFeatured(product.status),
      views: product.views,
      onTap: () => context.pushNamed(
        Routes.productDetailsView,
        arguments: {'type': 'home', 'productId': product.id ?? 0},
      ),
    );
  }
}
