import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/allSubCategories/data/models/all_sub_categories_model.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_cubit.dart';
import 'package:by3ly/features/allSubCategories/presentation/view_model/all_sub_categories_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dropdown_decoration.dart';

/// Dependent sub-category picker. Disabled until a top-level category is
/// chosen; shows a spinner while its list is loading. Locked sub-sections
/// cannot be selected and show the "available soon" popup instead.
class SubCategoryDropdown extends StatefulWidget {
  const SubCategoryDropdown({super.key});

  @override
  State<SubCategoryDropdown> createState() => _SubCategoryDropdownState();
}

class _SubCategoryDropdownState extends State<SubCategoryDropdown> {
  int _rejectVersion = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddNewAdCubit, AddNewAdStates>(
      builder: (context, adState) {
        final adCubit = AddNewAdCubit.get(context);
        if (adCubit.categoryId == null) {
          return DropdownButtonFormField<int>(
            items: const [],
            onChanged: null,
            decoration: dropdownDecoration(
              context.tr(LocaleKeys.subCategory),
              prefix: const Icon(
                Icons.account_tree_outlined,
                color: AppColors.mainColor,
                size: 20,
              ),
            ),
          );
        }
        return BlocBuilder<AllSubCategoriesCubit, AllSubCategoriesStates>(
          builder: (context, state) {
            if (state is GetAllSubCategoriesLoading) {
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
            final subs =
                AllSubCategoriesCubit.get(
                  context,
                ).allSubCategoriesModel?.data?.subCategories ??
                [];
            // Guard: a stale subCategoryId (e.g. category just changed
            // and the new list hasn't arrived) crashes the dropdown.
            final availableIds = subs
                .where((s) => isCategoryAvailable(s.isAvailable))
                .map((s) => s.id)
                .toSet();
            final safeSub = availableIds.contains(adCubit.subCategoryId)
                ? adCubit.subCategoryId
                : null;
            return DropdownButtonFormField<int>(
              key: ValueKey(
                'sub_${adCubit.categoryId}_${safeSub}_$_rejectVersion',
              ),
              initialValue: safeSub,
              isExpanded: true,
              items: subs.map((s) {
                final locked = !isCategoryAvailable(s.isAvailable);
                return DropdownMenuItem<int>(
                  value: s.id,
                  child: categoryDropdownLabel(s.name, locked: locked),
                );
              }).toList(),
              onChanged: (value) async {
                if (value == null) return;
                final selected = subs.firstWhere(
                  (s) => s.id == value,
                  orElse: () => SubCategories(),
                );
                if (!isCategoryAvailable(selected.isAvailable)) {
                  await showCategoryUnavailableDialog(context);
                  if (mounted) setState(() => _rejectVersion++);
                  return;
                }
                adCubit.selectSubCategory(value);
              },
              decoration: dropdownDecoration(
                context.tr(LocaleKeys.subCategory),
                prefix: const Icon(
                  Icons.account_tree_outlined,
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
