import 'package:by3ly/features/productsFilter/presentation/views/products_filter_sheet.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/products_filter_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_states.dart';

/// Opens the filter sheet; highlighted with a count badge while active.
class SearchFilterButton extends StatelessWidget {
  const SearchFilterButton({super.key});

  Future<void> _openFilterSheet(BuildContext context) async {
    final cubit = context.read<SearchCubit>();
    final result = await showProductsFilterSheet(
      context: context,
      initial: cubit.searchFilter,
      availableTypes: cubit.availableTypes,
    );
    if (result != null) cubit.applySearchFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchStates>(
      buildWhen: (_, curr) => curr is SearchFilterChangedState,
      builder: (context, _) => ProductsFilterButton(
        filter: context.read<SearchCubit>().searchFilter,
        onPressed: () => _openFilterSheet(context),
      ),
    );
  }
}
