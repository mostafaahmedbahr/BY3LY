import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/allSubCategoriesProducts/presentation/views/all_sub_categories_products_widgets/products_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_states.dart';
import 'search_filter_badge.dart';

/// Opens the filter sheet; highlighted with a count badge while active.
class SearchFilterButton extends StatelessWidget {
  const SearchFilterButton({super.key});

  Future<void> _openFilterSheet(BuildContext context) async {
    final cubit = SearchCubit.get(context);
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
      builder: (context, _) {
        final filter = SearchCubit.get(context).searchFilter;
        final active = !filter.isEmpty;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: () => _openFilterSheet(context),
              borderRadius: BorderRadius.circular(10),
              child: _FilterIconBox(active: active),
            ),
            if (active)
              PositionedDirectional(
                top: -6,
                start: -6,
                child: SearchFilterBadge(count: filter.activeCount),
              ),
          ],
        );
      },
    );
  }
}

class _FilterIconBox extends StatelessWidget {
  const _FilterIconBox({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: active ? AppColors.mainColor : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? AppColors.mainColor : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: active
                ? AppColors.mainColor.withValues(alpha: 0.30)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.tune,
        color: active ? AppColors.whiteColor : AppColors.accent,
      ),
    );
  }
}
