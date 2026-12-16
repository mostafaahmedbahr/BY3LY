import 'package:by3ly/features/productsFilter/presentation/views/products_filter_sheet.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/products_filter_button.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/products_query_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/all_sub_categories_products_cubit.dart';
import '../../view_model/all_sub_categories_products_states.dart';
import '../../view_model/sub_category_products_query_cubit.dart';

/// Search box and the filter button.
class SubCategoryProductsHeader extends StatelessWidget {
  const SubCategoryProductsHeader({super.key});

  Future<void> _openFilterSheet(BuildContext context) async {
    final cubit = context.read<AllSubCategoriesProductsCubit>();
    final result = await showProductsFilterSheet(
      context: context,
      initial: cubit.filter,
      availableTypes: cubit.availableTypes,
    );
    if (result != null && !cubit.isClosed) cubit.applyFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: ProductsQueryField<SubCategoryProductsQueryCubit>(),
        ),
        const SizedBox(width: 10),
        // A filter change always starts a page-1 load.
        BlocBuilder<
          AllSubCategoriesProductsCubit,
          AllSubCategoriesProductsStates
        >(
          buildWhen: (_, curr) => curr is GetAllSubCategoriesProductsLoading,
          builder: (context, _) => ProductsFilterButton(
            filter: context.read<AllSubCategoriesProductsCubit>().filter,
            onPressed: () => _openFilterSheet(context),
          ),
        ),
      ],
    );
  }
}
