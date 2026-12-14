import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../data/models/all_sub_categories_model.dart';
import 'sub_category_card.dart';

/// Two-column layout shared by the grid and its loading skeleton.
SliverGridDelegate _gridDelegate() => SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  crossAxisSpacing: 14.w,
  mainAxisSpacing: 16.h,
  childAspectRatio: 0.76,
);

/// Sliver grid of sub-sections. Tapping one opens its products.
class SubCategoriesGrid extends StatelessWidget {
  const SubCategoriesGrid({super.key, required this.subCategories});

  final List<SubCategory> subCategories;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: _gridDelegate(),
      itemCount: subCategories.length,
      itemBuilder: (context, index) =>
          SubCategoryCard(subCategory: subCategories[index]),
    );
  }
}

/// Skeleton with the same layout as [SubCategoriesGrid].
class SubCategoriesLoadingGrid extends StatelessWidget {
  const SubCategoriesLoadingGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: _gridDelegate(),
      itemCount: 6,
      itemBuilder: (_, _) => SimmerLoading(raduis: SubCategoryCard.radius()),
    );
  }
}
