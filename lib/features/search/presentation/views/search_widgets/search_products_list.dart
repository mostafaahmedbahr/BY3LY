import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../data/models/all_products_search_model.dart';
import '../../view_model/search_cubit.dart';
import '../../view_model/search_states.dart';
import 'search_item_widget.dart';
import 'search_pagination_footer.dart';

/// Results list; asks for the next page a bit before the bottom.
class SearchProductsList extends StatelessWidget {
  const SearchProductsList({
    super.key,
    required this.products,
    required this.paginationState,
  });

  /// Distance from the bottom (px) at which the next page is requested.
  static const _loadMoreThreshold = 300.0;

  final List<Products> products;
  final SearchStates paginationState;

  bool get _showFooter =>
      paginationState is SearchPaginatingState ||
      paginationState is SearchPaginationErrorState;

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter <= _loadMoreThreshold) {
      context.read<SearchCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(context, n),
      child: ListView.separated(
        itemCount: products.length + (_showFooter ? 1 : 0),
        separatorBuilder: (_, _) => const CustomSizedBox(height: 20),
        itemBuilder: (context, index) {
          if (index < products.length) {
            return SearchItemWidget(product: products[index]);
          }
          return SearchPaginationFooter(state: paginationState);
        },
      ),
    );
  }
}
