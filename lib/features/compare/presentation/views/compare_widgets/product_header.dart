import 'package:by3ly/core/shared_widgets/price_text.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:flutter/material.dart';

import '../../../data/models/compare_model.dart';
import '../../view_model/compare_cubit.dart';
import 'remove_from_compare_button.dart';

/// Product card above the comparison table, in the same visual language as
/// `ProductGridCard` (image, badges, heart, title, location, price, rating,
/// date and views), plus a button that removes it from the comparison.
///
/// Tapping the card opens the product's details.
class ProductHeader extends StatelessWidget {
  const ProductHeader({super.key, required this.product});

  final CompareProduct product;

  void _openDetails(BuildContext context) {
    final id = product.id;
    if (id == null) return;
    context.pushNamed(
      Routes.productDetailsView,
      arguments: {'type': 'home', 'productId': id},
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openDetails(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderImage(product: product),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: _HeaderInfo(product: product),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderImage extends StatelessWidget {
  const _HeaderImage({required this.product});

  final CompareProduct product;

  @override
  Widget build(BuildContext context) {
    final id = product.id;
    final isUrgent = product.isUrgent == true;
    final featured = isFeatured(product.status);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
          child: CustomNetWorkImage(
            imageUrl: product.image ?? '',
            raduis: 0,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 120,
          ),
        ),
        // Leaves room for the two buttons on the right.
        if (isUrgent || featured)
          Positioned(
            top: 8,
            left: 8,
            right: 84,
            child: ProductBadges(isUrgent: isUrgent, featured: featured),
          ),
        if (id != null) ...[
          Positioned(
            top: 8,
            right: 48,
            child: RemoveFromCompareButton(
              onTap: () => context.read<CompareCubit>().removeFromBasket(id),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: MinimalHeart(
              productId: id,
              initialIsFavourite: product.isFavourite,
            ),
          ),
        ],
      ],
    );
  }
}

class _HeaderInfo extends StatelessWidget {
  const _HeaderInfo({required this.product});

  final CompareProduct product;

  @override
  Widget build(BuildContext context) {
    final subtitle = [product.type, product.model].nonNulls.join('  •  ');
    final rate = product.rate == '-' ? null : product.rate;
    final views = product.views ?? 0;
    final secondary = TextStyle(
      fontSize: 11,
      color: context.colors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Fixed two-line height keeps both columns aligned.
        SizedBox(
          height: 32,
          child: Text(
            product.name ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: context.colors.text,
            ),
          ),
        ),
        if (product.location != null) ...[
          const SizedBox(height: 3),
          locationRow(context, product.location),
        ],
        const SizedBox(height: 4),
        if (subtitle.isNotEmpty) ...[
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: secondary,
          ),
          const SizedBox(height: 4),
        ],
        if (product.price != null || rate != null)
          Row(
            children: [
              Expanded(
                child: PriceText(
                  price: product.price,
                  salePrice: salePriceOf(
                    product.price,
                    product.finalPrice,
                    product.discount,
                  ),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.colors.text,
                  ),
                ),
              ),
              if (rate != null) ratingChip(context, rate),
            ],
          ),
        if (product.date != null || views > 0) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.date ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: secondary.copyWith(fontSize: 10),
                ),
              ),
              if (views > 0) ProductViewsLabel(views: views),
            ],
          ),
        ],
      ],
    );
  }
}
