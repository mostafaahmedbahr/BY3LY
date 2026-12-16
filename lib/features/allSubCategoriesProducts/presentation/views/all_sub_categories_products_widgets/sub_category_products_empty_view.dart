import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/all_sub_categories_products_cubit.dart';
import '../../view_model/sub_category_products_query_cubit.dart';

/// "No results" with a button that clears the query and the filter.
class SubCategoryProductsEmptyView extends StatelessWidget {
  const SubCategoryProductsEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final productsCubit = context.read<AllSubCategoriesProductsCubit>();
    final queryCubit = context.read<SubCategoryProductsQueryCubit>();
    final hasFilter = !productsCubit.filter.isEmpty;
    final canClear = queryCubit.hasQuery || hasFilter;
    final textStyle = AppStyles.textStyle14W500White.copyWith(
      color: context.colors.textSecondary,
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 64, color: context.colors.textSecondary),
          const SizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.noResults),
            textAlign: TextAlign.center,
            style: textStyle,
          ),
          const SizedBox(height: 12),
          if (canClear)
            TextButton(
              onPressed: () {
                queryCubit.clear();
                // Clearing an empty filter would only refetch the same page.
                if (hasFilter) productsCubit.clearFilter();
              },
              child: Text(
                context.tr(LocaleKeys.clearAll),
                style: const TextStyle(color: AppColors.mainColor),
              ),
            ),
        ],
      ),
    );
  }
}
