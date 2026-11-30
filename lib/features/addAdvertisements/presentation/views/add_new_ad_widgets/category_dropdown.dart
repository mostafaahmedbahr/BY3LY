import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/allCategories/data/models/all_categories_model.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_cubit.dart';
import 'package:by3ly/features/allCategories/presentation/view_model/all_categories_states.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dropdown_decoration.dart';

/// Top-level category picker. Picking one resets the sub-category and
/// re-fetches the matching sub-categories. Locked sections (`is_available: 0`)
/// show the "available soon" popup and cannot be selected.
class CategoryDropdown extends StatefulWidget {
  const CategoryDropdown({super.key});

  @override
  State<CategoryDropdown> createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<CategoryDropdown> {
  int _rejectVersion = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
      builder: (context, adState) {
        final adCubit = AddNewAdCubit.get(context);
        return BlocBuilder<AllCategoriesCubit, AllCategoriesStates>(
          builder: (context, state) {
            if (state is GetAllCategoriesLoading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            final categories =
                context
                    .read<AllCategoriesCubit>()
                    .allCategoriesModel
                    ?.data
                    ?.categories ??
                [];
            // Guard: passing a value that is not in items crashes
            // DropdownButtonFormField (assertion). Locked categories are
            // never valid values either. Fall back to null.
            final availableIds = categories
                .where((c) => isCategoryAvailable(c.isAvailable))
                .map((c) => c.id)
                .toSet();
            final safeCat = availableIds.contains(adCubit.categoryId)
                ? adCubit.categoryId
                : null;
            return DropdownButtonFormField<int>(
              key: ValueKey('cat_${safeCat}_$_rejectVersion'),
              initialValue: safeCat,
              isExpanded: true,
              items: categories.map((c) {
                final locked = !isCategoryAvailable(c.isAvailable);
                return DropdownMenuItem<int>(
                  value: c.id,
                  child: categoryDropdownLabel(c.name, locked: locked),
                );
              }).toList(),
              onChanged: (value) async {
                if (value == null) return;
                final selected = categories.firstWhere(
                  (c) => c.id == value,
                  orElse: () => Categories(),
                );
                if (!isCategoryAvailable(selected.isAvailable)) {
                  await showCategoryUnavailableDialog(context);
                  if (mounted) setState(() => _rejectVersion++);
                  return;
                }
                adCubit.selectCategory(value);
                AllSubCategoriesCubit.get(
                  context,
                ).getAllSubCategories(categoryId: value);
              },
              decoration: dropdownDecoration(
                context.tr(LocaleKeys.category),
                prefix: const Icon(
                  Icons.grid_view_rounded,
                  color: AppColors.mainColor,
                  size: 20,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
