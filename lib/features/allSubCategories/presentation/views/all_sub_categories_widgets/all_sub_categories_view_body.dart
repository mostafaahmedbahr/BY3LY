import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../view_model/all_sub_categories_cubit.dart';
import '../../view_model/all_sub_categories_states.dart';
import 'main_category_info.dart';
import 'sub_categories_grid.dart';

class AllSubCategoriesViewBody extends StatelessWidget {
  const AllSubCategoriesViewBody({
    super.key,
    required this.mainCategoryId,
    required this.mainCategoryName,
    required this.mainCategoryImage,
    this.mainCategoryIsAvailable = true,
  });

  final int mainCategoryId;
  final String mainCategoryName;
  final String mainCategoryImage;
  final bool mainCategoryIsAvailable;

  @override
  Widget build(BuildContext context) {
    if (!mainCategoryIsAvailable) {
      return const CategoryUnavailablePlaceholder();
    }

    final cubit = context.read<AllSubCategoriesCubit>();
    Future<void> refresh() => cubit.getAllSubCategories(
      categoryId: mainCategoryId,
      forceRefresh: true,
    );

    return BlocBuilder<AllSubCategoriesCubit, AllSubCategoriesStates>(
      builder: (context, state) => switch (state) {
        AllSubCategoriesInitState() || GetAllSubCategoriesLoading() => _Content(
          header: _header(null),
          body: const SubCategoriesLoadingGrid(),
          scrollable: false,
        ),
        GetAllSubCategoriesError(:final message) => CustomErrorWidget(
          error: message,
          onTap: refresh,
        ),
        GetAllSubCategoriesSuccess(:final subCategories) => RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: refresh,
          child: _Content(
            header: _header(subCategories.length),
            body: subCategories.isEmpty
                ? const _EmptySubCategories()
                : SubCategoriesGrid(subCategories: subCategories),
          ),
        ),
      },
    );
  }

  Widget _header(int? count) => MainCategoryInfo(
    mainCategoryName: mainCategoryName,
    mainCategoryImage: mainCategoryImage,
    subCategoriesCount: count,
  );
}

/// The category header above a sliver [body], in one scroll view.
class _Content extends StatelessWidget {
  const _Content({
    required this.header,
    required this.body,
    this.scrollable = true,
  });

  final Widget header;
  final Widget body;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      // Always scrollable so pull-to-refresh works on a short list.
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics())
          : const NeverScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          sliver: SliverToBoxAdapter(child: header),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          sliver: body,
        ),
      ],
    );
  }
}

class _EmptySubCategories extends StatelessWidget {
  const _EmptySubCategories();

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Text(
          context.tr(LocaleKeys.noSubCategoriesYet),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.colors.textSecondary),
        ),
      ),
    );
  }
}
