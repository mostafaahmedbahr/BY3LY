import 'package:by3ly/core/shared_widgets/container_search_widget.dart';
import 'package:flutter/material.dart';

import '../../../data/models/product_details_model.dart';
import 'related_product_card.dart';

/// Search box above a two-column grid of every related product.
class AllRelatedProductsViewBody extends StatelessWidget {
  const AllRelatedProductsViewBody({super.key, required this.relatedProducts});

  final List<RelatedProduct> relatedProducts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ContainerSearchWidget(),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                // A fixed height rather than a ratio, so narrow screens
                // don't overflow.
                mainAxisExtent: 235,
              ),
              itemCount: relatedProducts.length,
              itemBuilder: (context, index) =>
                  RelatedProductCard(item: relatedProducts[index]),
            ),
          ),
        ],
      ),
    );
  }
}
