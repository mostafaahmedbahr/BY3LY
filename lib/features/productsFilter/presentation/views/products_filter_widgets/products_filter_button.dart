import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../data/models/products_filter.dart';
import 'products_filter_badge.dart';

/// Square "tune" button that opens the filter sheet; highlighted with a
/// count badge while [filter] is active.
class ProductsFilterButton extends StatelessWidget {
  const ProductsFilterButton({
    super.key,
    required this.filter,
    required this.onPressed,
  });

  final ProductsFilter filter;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final active = !filter.isEmpty;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: _FilterIconBox(active: active),
        ),
        if (active)
          PositionedDirectional(
            top: -6,
            start: -6,
            child: ProductsFilterBadge(count: filter.activeCount),
          ),
      ],
    );
  }
}

class _FilterIconBox extends StatelessWidget {
  const _FilterIconBox({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: active ? AppColors.mainColor : context.colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? AppColors.mainColor : context.colors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: active
                ? AppColors.mainColor.withValues(alpha: 0.30)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.tune,
        color: active ? AppColors.whiteColor : context.colors.accent,
      ),
    );
  }
}
