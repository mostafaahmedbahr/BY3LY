import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/all_sub_categories_products_cubit.dart';

/// Loader while the next page loads, or its [error] with a retry button.
class SubCategoryProductsPaginationFooter extends StatelessWidget {
  const SubCategoryProductsPaginationFooter({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = error;
    if (message == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.colors.textSecondary),
          ),
          TextButton(
            onPressed: context.read<AllSubCategoriesProductsCubit>().loadMore,
            child: Text(
              context.tr(LocaleKeys.retry),
              style: const TextStyle(color: AppColors.mainColor),
            ),
          ),
        ],
      ),
    );
  }
}
