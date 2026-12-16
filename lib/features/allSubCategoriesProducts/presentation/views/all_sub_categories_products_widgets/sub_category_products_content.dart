import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/features/productsFilter/presentation/views/products_filter_widgets/active_filter_chips.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/all_sub_categories_products_model.dart';
import '../../view_model/all_sub_categories_products_cubit.dart';
import '../../view_model/all_sub_categories_products_states.dart';
import 'sub_category_products_empty_view.dart';
import 'sub_category_products_grid.dart';

/// Active filter chips, the results count and the grid (or empty view).
class SubCategoryProductsContent extends StatelessWidget {
  const SubCategoryProductsContent({
    super.key,
    required this.products,
    required this.paginationState,
  });

  final List<SubCategoryProduct> products;
  final AllSubCategoriesProductsStates paginationState;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AllSubCategoriesProductsCubit>();
    final filter = cubit.filter;
    final showEmpty = products.isEmpty && !cubit.isLoadingMore;

    return Column(
      children: [
        if (!filter.isEmpty) ...[
          ActiveFilterChips(filter: filter, onChanged: cubit.applyFilter),
          const SizedBox(height: 8),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            '${context.tr(LocaleKeys.productsShow)} (${products.length})',
            style: AppStyles.textStyle14W500White.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: showEmpty
              ? const SubCategoryProductsEmptyView()
              : SubCategoryProductsGrid(
                  products: products,
                  paginationState: paginationState,
                ),
        ),
      ],
    );
  }
}
