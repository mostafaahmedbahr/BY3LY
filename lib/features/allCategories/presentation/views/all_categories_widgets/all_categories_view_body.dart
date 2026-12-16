import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../view_model/all_categories_cubit.dart';
import '../../view_model/all_categories_states.dart';
import 'all_categories_list.dart';
import 'all_categories_loading_list.dart';

class AllCategoriesViewBody extends StatelessWidget {
  const AllCategoriesViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AllCategoriesCubit>();
    Future<void> refresh() => cubit.getAllCategories(forceRefresh: true);

    return BlocBuilder<AllCategoriesCubit, AllCategoriesStates>(
      builder: (context, state) => switch (state) {
        AllCategoriesInitState() ||
        GetAllCategoriesLoading() => const AllCategoriesLoadingList(),
        GetAllCategoriesError(:final message) => CustomErrorWidget(
          error: message,
          onTap: refresh,
        ),
        GetAllCategoriesSuccess(:final categories) => RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: refresh,
          child: categories.isEmpty
              ? const _EmptyCategories()
              : AllCategoriesList(categories: categories),
        ),
      },
    );
  }
}

/// Scrollable so pull-to-refresh still works on an empty list.
class _EmptyCategories extends StatelessWidget {
  const _EmptyCategories();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(child: Text(context.tr(LocaleKeys.noCategoriesYet))),
        ),
      ),
    );
  }
}
