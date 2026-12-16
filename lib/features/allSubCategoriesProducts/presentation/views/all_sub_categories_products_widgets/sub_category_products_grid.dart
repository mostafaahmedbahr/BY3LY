import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/all_sub_categories_products_model.dart';
import '../../view_model/all_sub_categories_products_cubit.dart';
import '../../view_model/all_sub_categories_products_states.dart';
import 'all_sub_categories_products_list_item.dart';
import 'sub_category_products_pagination_footer.dart';

/// Two-column products grid; asks for the next page a bit before the bottom.
class SubCategoryProductsGrid extends StatelessWidget {
  const SubCategoryProductsGrid({
    super.key,
    required this.products,
    required this.paginationState,
  });

  /// Fixed card height (not an aspect ratio) so narrow screens never
  /// overflow. Shared with the loading skeleton.
  static const double itemExtent = 235;

  /// Distance from the bottom (px) at which the next page is requested.
  static const _loadMoreThreshold = 300.0;

  final List<SubCategoryProduct> products;
  final AllSubCategoriesProductsStates paginationState;

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter <= _loadMoreThreshold) {
      context.read<AllSubCategoriesProductsCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = paginationState;
    return Column(
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(context, n),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: itemExtent,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  AllSubCategoriesProductsListItem(product: products[index]),
            ),
          ),
        ),
        // Loaded products stay visible while the next page loads or fails.
        if (state is GetAllSubCategoriesProductsPaginating)
          const SubCategoryProductsPaginationFooter()
        else if (state is GetAllSubCategoriesProductsPaginationError)
          SubCategoryProductsPaginationFooter(error: state.message),
      ],
    );
  }
}
