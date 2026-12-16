import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/active_filter_chips.dart';
import 'package:flutter/material.dart';

import '../../../data/models/all_products_search_model.dart';
import '../../view_model/search_cubit.dart';
import '../../view_model/search_states.dart';
import 'search_empty_view.dart';
import 'search_products_list.dart';
import 'search_results_count.dart';

/// Active filter chips, the results count and the list (or empty view).
class SearchResultsContent extends StatelessWidget {
  const SearchResultsContent({
    super.key,
    required this.products,
    required this.paginationState,
  });

  final List<Products> products;
  final SearchStates paginationState;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final filter = cubit.searchFilter;
    final showEmpty = products.isEmpty && !cubit.isLoadingMore;

    return Column(
      children: [
        if (!filter.isEmpty) ...[
          ActiveFilterChips(filter: filter, onChanged: cubit.applySearchFilter),
          const CustomSizedBox(height: 8),
        ],
        SearchResultsCount(count: products.length),
        const CustomSizedBox(height: 8),
        Expanded(
          child: showEmpty
              ? const SearchEmptyView()
              : SearchProductsList(
                  products: products,
                  paginationState: paginationState,
                ),
        ),
      ],
    );
  }
}
