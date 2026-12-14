import 'package:flutter/material.dart';

import '../../../../../core/shared_widgets/shimmer_loading.dart';
import 'all_categories_list.dart';
import 'category_list_tile.dart';

/// Skeleton with the same size and spacing as [AllCategoriesList].
class AllCategoriesLoadingList extends StatelessWidget {
  const AllCategoriesLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: allCategoriesListPadding(),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 8,
      separatorBuilder: (_, _) => SizedBox(height: allCategoriesListSpacing()),
      itemBuilder: (_, _) => SimmerLoading(
        height: CategoryListTile.height(),
        raduis: CategoryListTile.radius(),
      ),
    );
  }
}
