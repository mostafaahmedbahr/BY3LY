import 'package:flutter/material.dart';

import '../../../data/models/product_details_model.dart';
import 'related_product_card.dart';

/// Horizontal strip of related products.
class RelatedProductsList extends StatelessWidget {
  const RelatedProductsList({super.key, required this.relatedProducts});

  final List<RelatedProduct> relatedProducts;

  @override
  Widget build(BuildContext context) {
    if (relatedProducts.isEmpty) return const SizedBox.shrink();
    // Card height breakdown (tight, no dead space):
    // image 110 + padding 18 + title 32 + spacing 4 + price ~21 + date ~14 = ~199
    // + location (~16) when present = ~215. 240 fits the tallest case.
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: relatedProducts.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) => SizedBox(
          width: 165,
          child: RelatedProductCard(
            item: relatedProducts[index],
            imageHeight: 110,
          ),
        ),
      ),
    );
  }
}
