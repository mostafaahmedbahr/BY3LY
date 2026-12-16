import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:by3ly/core/shared_widgets/category_availability.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/features/allSubCategories/presentation/views/all_sub_categories_args.dart';
import 'package:flutter/material.dart';

/// Premium category chip: white rounded card, hairline border, soft shadow,
/// rounded-square image and a dark medium-weight label beneath it.
class CategoriesListItem extends StatelessWidget {
  const CategoriesListItem({
    super.key,
    required this.id,
    required this.image,
    required this.name,
    this.isAvailable,
  });

  final int id;
  final String image;
  final String name;
  final int? isAvailable;

  @override
  Widget build(BuildContext context) {
    final locked = !isCategoryAvailable(isAvailable);

    return InkWell(
      onTap: () {
        if (locked) {
          showCategoryUnavailableDialog(context);
          return;
        }
        context.pushNamed(
          Routes.allSubCategoriesView,
          arguments: AllSubCategoriesArgs(
            mainCategoryId: id,
            mainCategoryName: name,
            mainCategoryImage: image,
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  width: 68,
                  height: 54,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.colors.border, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: CustomNetWorkImage(
                    imageUrl: image,
                    raduis: 12,
                    height: 46,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                if (locked) const CategoryLockOverlay(radius: 16),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.text,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
