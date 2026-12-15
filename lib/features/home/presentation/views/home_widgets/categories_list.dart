import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../data/models/home_model.dart';
import 'categories_list_item.dart';
import 'section_header.dart';

/// Categories title + a horizontal row of the first few categories; the full
/// list lives in the see-all page.
class CategoriesList extends StatelessWidget {
  const CategoriesList({super.key, required this.categories});

  final List<HomeCategory> categories;

  static const _maxVisible = 5;

  @override
  Widget build(BuildContext context) {
    final visible = categories.take(_maxVisible).toList();
    return Column(
      children: [
        SectionHeader(
          title: context.tr(LocaleKeys.categories),
          actionLabel: context.tr(LocaleKeys.seeAll),
          onAction: () => context.pushNamed(Routes.allCategoriesView),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: visible.length,
            separatorBuilder: (_, _) => const Gap(14),
            itemBuilder: (context, index) {
              final category = visible[index];
              return CategoriesListItem(
                id: category.id ?? 0,
                image: category.image ?? '',
                name: category.name ?? '',
                isAvailable: category.isAvailable,
              );
            },
          ),
        ),
      ],
    );
  }
}
