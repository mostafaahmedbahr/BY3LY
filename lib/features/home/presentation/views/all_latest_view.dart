import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/home_model.dart';
import 'home_widgets/latest_products_list_item.dart';
import 'home_widgets/searchable_products_grid.dart';

/// Full latest-arrivals page — same product cards as the home section, with
/// the local search box used by the most-viewed "see all" page.
class AllLatestView extends StatelessWidget {
  const AllLatestView({super.key, required this.latest});

  final List<Latest> latest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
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
        title: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: const Icon(
                Icons.fiber_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr(LocaleKeys.latest),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SearchableProductsGrid<Latest>(
        items: latest,
        itemBuilder: (item) => LatestProductsListItem(latest: item),
        searchableText: (item) => [
          item.name ?? '',
          item.desc ?? '',
          item.description ?? '',
          item.price ?? '',
          item.location ?? '',
          item.type ?? '',
          item.model ?? '',
        ],
      ),
    );
  }
}
