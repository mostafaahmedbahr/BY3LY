import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

import 'all_sub_categories_widgets/all_sub_categories_app_bar.dart';
import 'all_sub_categories_widgets/all_sub_categories_view_body.dart';

/// Sub-sections of one main category. The route provides an
/// [AllSubCategoriesCubit] that has already started loading them.
class AllSubCategoriesView extends StatelessWidget {
  const AllSubCategoriesView({
    super.key,
    required this.mainCategoryName,
    required this.mainCategoryId,
    required this.mainCategoryImage,
    this.mainCategoryIsAvailable = true,
  });

  final String mainCategoryName;
  final String mainCategoryImage;
  final int mainCategoryId;
  final bool mainCategoryIsAvailable;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AllSubCategoriesAppBar(title: mainCategoryName),
      body: AllSubCategoriesViewBody(
        mainCategoryId: mainCategoryId,
        mainCategoryName: mainCategoryName,
        mainCategoryImage: mainCategoryImage,
        mainCategoryIsAvailable: mainCategoryIsAvailable,
      ),
    );
  }
}
