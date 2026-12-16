import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import 'all_sub_categories_products_widgets/all_sub_categories_products_view_body.dart';

/// Products of one sub-category. Expects an [AllSubCategoriesProductsCubit]
/// above it (provided by the router).
class AllSubCategoriesProductsView extends StatelessWidget {
  const AllSubCategoriesProductsView({
    super.key,
    required this.subCategoryName,
  });

  final String subCategoryName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: AppColors.darkMainColor,
        elevation: 0,
        titleSpacing: 0,
        surfaceTintColor: AppColors.mainColor,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.darkMainColor,
                AppColors.mainColor,
                AppColors.secondColor,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        title: Text(
          subCategoryName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: const AllSubCategoriesProductsViewBody(),
    );
  }
}
