import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/all_sub_categories_products_cubit.dart';
import '../../view_model/all_sub_categories_products_states.dart';
import '../../view_model/sub_category_products_query_cubit.dart';
import 'all_sub_categories_products_loading.dart';
import 'sub_category_products_content.dart';

/// Picks loading / error / results for the products grid.
class SubCategoryProductsResults extends StatelessWidget {
  const SubCategoryProductsResults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AllSubCategoriesProductsCubit,
      AllSubCategoriesProductsStates
    >(
      builder: (context, state) {
        final cubit = context.read<AllSubCategoriesProductsCubit>();
        switch (state) {
          case AllSubCategoriesProductsInitState() ||
              GetAllSubCategoriesProductsLoading():
            return const AllSubCategoriesProductsLoading();
          case GetAllSubCategoriesProductsError(:final message):
            return CustomErrorWidget(error: message, onTap: cubit.fetch);
          case GetAllSubCategoriesProductsSuccess() ||
              GetAllSubCategoriesProductsPaginating() ||
              GetAllSubCategoriesProductsPaginationError():
            // Re-filters only when the debounced query changes.
            return BlocBuilder<SubCategoryProductsQueryCubit, String>(
              builder: (context, _) => SubCategoryProductsContent(
                products: context
                    .read<SubCategoryProductsQueryCubit>()
                    .visibleProducts(cubit.products, cubit.filter),
                paginationState: state,
              ),
            );
        }
      },
    );
  }
}
