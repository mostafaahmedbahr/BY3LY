import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/products_filter.dart';
import 'package:flutter/material.dart';

import '../../view_model/search_cubit.dart';
import 'active_filter_chip.dart';

/// One removable chip per active filter.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({super.key, required this.filter});

  final ProductsFilter filter;

  /// Each chip's label and the filter left once that chip is removed.
  List<({String label, ProductsFilter withoutIt})> get _chips {
    final f = filter;
    return [
      if (f.categoryId != null)
        (
          label: f.categoryName ?? '${f.categoryId}',
          withoutIt: f.copyWith(clearCategory: true, clearSubCategory: true),
        ),
      if (f.subCategoryId != null)
        (
          label: f.subCategoryName ?? '${f.subCategoryId}',
          withoutIt: f.copyWith(clearSubCategory: true),
        ),
      if (f.type != null)
        (label: f.type!, withoutIt: f.copyWith(clearType: true)),
      if (f.minPrice != null || f.maxPrice != null)
        (
          label:
              '${f.minPrice?.toStringAsFixed(0) ?? ''} - '
              '${f.maxPrice?.toStringAsFixed(0) ?? ''}',
          withoutIt: f.copyWith(clearPrice: true),
        ),
      if (f.cityId != null)
        (label: f.placeLabel, withoutIt: f.copyWith(clearPlace: true)),
      if (f.shippingType != null)
        (label: f.shippingType!, withoutIt: f.copyWith(clearShipping: true)),
      if (f.condition != null)
        (label: f.condition!, withoutIt: f.copyWith(clearCondition: true)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cubit = SearchCubit.get(context);
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final chip in _chips)
            ActiveFilterChip(
              label: chip.label,
              onDeleted: () => cubit.applySearchFilter(chip.withoutIt),
            ),
        ],
      ),
    );
  }
}
