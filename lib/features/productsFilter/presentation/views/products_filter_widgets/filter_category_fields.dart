import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/features/allCategories/data/models/all_categories_model.dart'
    as cats;
import 'package:by3ly/features/allSubCategories/data/models/all_sub_categories_model.dart'
    as subs;
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'filter_disabled_hint.dart';
import 'filter_field_parts.dart';

/// Category and sub-category dropdowns side by side (related fields).
class FilterCategoryFields extends StatelessWidget {
  const FilterCategoryFields({
    super.key,
    required this.categories,
    required this.loadingCategories,
    required this.categoriesError,
    required this.onRetryCategories,
    required this.categoryId,
    required this.onCategoryChanged,
    required this.subCategories,
    required this.loadingSubCategories,
    required this.subCategoryId,
    required this.onSubCategoryChanged,
    required this.rejectVersion,
  });

  final List<cats.MainCategory> categories;
  final bool loadingCategories;
  final String? categoriesError;
  final VoidCallback onRetryCategories;
  final int? categoryId;
  final ValueChanged<int?> onCategoryChanged;

  final List<subs.SubCategory> subCategories;
  final bool loadingSubCategories;
  final int? subCategoryId;
  final ValueChanged<int?> onSubCategoryChanged;

  /// Bumped when a locked category is rejected, so the dropdown rebuilds
  /// and does not keep showing it.
  final int rejectVersion;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _categoryField(context)),
        const SizedBox(width: 10),
        Expanded(child: _subCategoryField(context)),
      ],
    );
  }

  Widget _categoryField(BuildContext context) {
    if (loadingCategories) return const FilterFieldLoader();
    final error = categoriesError;
    if (error != null && categories.isEmpty) {
      return FilterLoadError(message: error, onRetry: onRetryCategories);
    }
    final available = {
      for (final c in categories)
        if (c.isAvailable) c.id,
    };
    final selected = available.contains(categoryId) ? categoryId : null;
    return DropdownButtonFormField<int>(
      key: ValueKey('filter_cat_${selected}_$rejectVersion'),
      initialValue: selected,
      isExpanded: true,
      items: [
        for (final c in categories)
          DropdownMenuItem<int>(
            value: c.id,
            child: categoryDropdownLabel(c.name, locked: !c.isAvailable),
          ),
      ],
      onChanged: onCategoryChanged,
      decoration: filterFieldDecoration(
        context,
        context.tr(LocaleKeys.chooseCategory),
        Icons.grid_view_rounded,
      ),
    );
  }

  Widget _subCategoryField(BuildContext context) {
    final label = context.tr(LocaleKeys.chooseSubCategory);
    if (categoryId == null) return FilterDisabledHint(text: label);
    if (loadingSubCategories) return const FilterFieldLoader();
    if (subCategories.isEmpty) return const FilterNoOptions();
    final ids = {for (final s in subCategories) s.id};
    final selected = ids.contains(subCategoryId) ? subCategoryId : null;
    return DropdownButtonFormField<int>(
      key: ValueKey('filter_sub_${categoryId}_$selected'),
      initialValue: selected,
      isExpanded: true,
      items: [
        for (final s in subCategories)
          DropdownMenuItem<int>(
            value: s.id,
            child: Text(s.name ?? '', overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onSubCategoryChanged,
      decoration: filterFieldDecoration(
        context,
        label,
        Icons.account_tree_outlined,
      ),
    );
  }
}
