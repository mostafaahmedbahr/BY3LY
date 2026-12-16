import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/features/allSubCategories/presentation/views/all_sub_categories_args.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import '../../../data/models/all_categories_model.dart';
import 'category_list_tile.dart';

/// Shared padding / spacing so the skeleton lines up with the real list.
EdgeInsets allCategoriesListPadding() =>
    EdgeInsets.symmetric(vertical: 12.h, horizontal: 18.w);
double allCategoriesListSpacing() => 5.h;

/// Animated list of main categories. Tapping an available one opens its
/// sub-categories; a locked one shows the "available soon" popup.
class AllCategoriesList extends StatelessWidget {
  const AllCategoriesList({super.key, required this.categories});

  final List<MainCategory> categories;

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: ListView.separated(
        padding: allCategoriesListPadding(),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: categories.length,
        separatorBuilder: (_, _) =>
            SizedBox(height: allCategoriesListSpacing()),
        itemBuilder: (context, index) => AnimationConfiguration.staggeredList(
          position: index,
          duration: const Duration(milliseconds: 450),
          child: SlideAnimation(
            verticalOffset: 25,
            child: FadeInAnimation(
              child: _CategoryItem(category: categories[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({required this.category});

  final MainCategory category;

  @override
  Widget build(BuildContext context) {
    return CategoryListTile(
      title: category.name ?? '',
      subtitle:
          '${category.subCategories.length} ${context.tr(LocaleKeys.subCategoriesSuffix)}',
      image: category.image,
      locked: !category.isAvailable,
      onTap: () => _open(context),
    );
  }

  void _open(BuildContext context) {
    if (!category.isAvailable) {
      showCategoryUnavailableDialog(context);
      return;
    }
    final id = category.id;
    if (id == null) return;
    context.pushNamed(
      Routes.allSubCategoriesView,
      arguments: AllSubCategoriesArgs(
        mainCategoryId: id,
        mainCategoryName: category.name ?? '',
        mainCategoryImage: category.image ?? '',
      ),
    );
  }
}
