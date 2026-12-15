import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Star pill with the product's average rating and its review count.
class ProductRateBadge extends StatelessWidget {
  const ProductRateBadge({super.key, required this.rate, this.reviewsCount});

  final int rate;
  final int? reviewsCount;

  @override
  Widget build(BuildContext context) {
    final count = reviewsCount;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xffFFF8E6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 15,
            color: AppColors.yellowColor,
          ),
          const SizedBox(width: 3),
          Text(
            count != null ? '$rate ($count)' : '$rate',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xff1F2937),
            ),
          ),
        ],
      ),
    );
  }
}
