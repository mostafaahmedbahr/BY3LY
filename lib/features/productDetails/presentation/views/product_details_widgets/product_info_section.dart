import 'package:by3ly/core/utils/sale_price.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:flutter/material.dart';

import '../../../data/models/product_details_model.dart';
import 'product_description.dart';
import 'product_location_chip.dart';
import 'product_price_row.dart';

/// Title, badges, location, price and description of the product.
class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final location = product.location?.toString().trim() ?? '';
    final desc = product.desc?.trim() ?? '';
    final isUrgent = product.isUrgent == true;
    final featured = isFeatured(product.status);
    final views = product.views ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name ?? '',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 19,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: context.colors.text,
            letterSpacing: -0.1,
          ),
        ),
        // Urgent / featured badges + total views.
        if (isUrgent || featured || views > 0) ...[
          const CustomSizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isUrgent)
                const ProductBadges(isUrgent: true, elevated: false),
              if (featured)
                const ProductBadges(featured: true, elevated: false),
              if (views > 0) ProductViewsLabel(views: views, fontSize: 12),
            ],
          ),
        ],
        const CustomSizedBox(height: 12),
        if (location.isNotEmpty) ...[
          ProductLocationChip(location: location),
          const CustomSizedBox(height: 14),
        ],
        ProductPriceRow(
          price: product.price ?? '',
          salePrice: salePriceOf(
            product.price,
            product.finalPrice,
            product.discount,
          ),
          currency: product.currency?.trim() ?? '',
        ),
        if (desc.isNotEmpty) ...[
          const CustomSizedBox(height: 14),
          ProductDescription(description: desc),
        ],
      ],
    );
  }
}
