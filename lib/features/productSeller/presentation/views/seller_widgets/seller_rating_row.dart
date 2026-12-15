import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Star, rating and, when known, the reviews count — on a dark background.
class SellerRatingRow extends StatelessWidget {
  const SellerRatingRow({super.key, required this.rating, this.reviewsCount});

  final double rating;
  final int? reviewsCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.yellowColor, size: 16),
        const SizedBox(width: 3),
        Text(
          '$rating',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (reviewsCount != null) ...[
          const SizedBox(width: 6),
          Text(
            '($reviewsCount)',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 11.5,
            ),
          ),
        ],
      ],
    );
  }
}
