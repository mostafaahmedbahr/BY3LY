import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

import 'sub_category_products_grid.dart';

/// Shimmer skeleton mirroring [SubCategoryProductsGrid]:
/// image block + text lines in a 2-column grid.
class AllSubCategoriesProductsLoading extends StatelessWidget {
  const AllSubCategoriesProductsLoading({super.key, this.itemCount = 10});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: itemCount,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: SubCategoryProductsGrid.itemExtent,
      ),
      itemBuilder: (context, index) => const _SkeletonCard(),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: SimmerLoading(raduis: 10)),
          SizedBox(height: 8),
          SimmerLoading(height: 12, raduis: 6),
          SizedBox(height: 6),
          SimmerLoading(height: 10, width: 100, raduis: 6),
        ],
      ),
    );
  }
}
