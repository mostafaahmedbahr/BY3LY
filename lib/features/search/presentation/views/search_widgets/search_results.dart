import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_query_cubit.dart';
import '../../view_model/search_states.dart';
import 'all_products_search_list_loading.dart';
import 'search_results_content.dart';

/// Picks loading / error / results for the search list.
class SearchResults extends StatelessWidget {
  const SearchResults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchStates>(
      builder: (context, state) {
        final cubit = context.read<SearchCubit>();
        final nothingShown = cubit.products.isEmpty;

        if (state is SearchLoadingState && nothingShown) {
          return const AllProductsSearchListLoading();
        }
        if (state is SearchErrorState && nothingShown) {
          return CustomErrorWidget(
            error: state.error,
            onTap: cubit.getAllProductsForSearch,
          );
        }
        // Re-filters only when the debounced query changes.
        return BlocBuilder<SearchQueryCubit, String>(
          builder: (context, _) => SearchResultsContent(
            products: context.read<SearchQueryCubit>().visibleProducts(
              cubit.products,
              cubit.searchFilter,
            ),
            paginationState: state,
          ),
        );
      },
    );
  }
}
