import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Thumbnail strip under the hero. Selected thumb has brand-green frame + glow.
class ProductImagesList extends StatelessWidget {
  const ProductImagesList({
    super.key,
    required this.images,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 66,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        clipBehavior: Clip.none,
        itemCount: images.length,
        separatorBuilder: (context, index) => const CustomSizedBox(width: 10),
        itemBuilder: (context, index) {
          final selected = selectedIndex == index;
          return InkWell(
            onTap: () => onSelected(index),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 60,
              width: 60,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: selected
                    ? AppColors.mainColor.withValues(alpha: 0.10)
                    : Colors.transparent,
                border: Border.all(
                  width: selected ? 2 : 1.2,
                  color: selected ? AppColors.mainColor : context.colors.border,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.mainColor.withValues(alpha: 0.30),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: CustomNetWorkImage(
                  height: 60,
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                  raduis: 0,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
