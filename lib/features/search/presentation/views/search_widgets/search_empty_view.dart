import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_query_cubit.dart';

/// "No results" with a button that clears the query and the filter.
class SearchEmptyView extends StatelessWidget {
  const SearchEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final searchCubit = context.read<SearchCubit>();
    final queryCubit = context.read<SearchQueryCubit>();
    final canClear = queryCubit.hasQuery || !searchCubit.searchFilter.isEmpty;
    final textStyle = AppStyles.textStyle14W500White.copyWith(
      color: context.colors.textSecondary,
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 64, color: context.colors.textSecondary),
          const CustomSizedBox(height: 12),
          Text(
            context.tr(LocaleKeys.noResults),
            textAlign: TextAlign.center,
            style: textStyle,
          ),
          const CustomSizedBox(height: 12),
          if (canClear)
            TextButton(
              onPressed: () {
                queryCubit.clear();
                searchCubit.clearSearchFilter();
              },
              child: Text(
                context.tr(LocaleKeys.clearAll),
                style: TextStyle(color: context.colors.accent),
              ),
            ),
        ],
      ),
    );
  }
}
