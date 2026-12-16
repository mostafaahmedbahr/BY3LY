import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/features/productSeller/data/models/product_seller_model.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:flutter/material.dart';

import 'seller_app_bar.dart';
import 'seller_avatar.dart';
import 'seller_contact_button.dart';
import 'seller_rating_row.dart';

/// The seller's identity panel at the top of the page: avatar, name, rating
/// and a "contact now" button, hidden on the user's own profile.
class SellerHeroCard extends StatelessWidget {
  const SellerHeroCard({
    super.key,
    required this.seller,
    required this.sellerId,
  });

  final Seller seller;
  final int sellerId;

  /// Whether the signed-in user is this seller. False when no
  /// [ProfileCubit] is provided above, e.g. for a guest.
  bool _isOwnProfile(BuildContext context) {
    try {
      return context.read<ProfileCubit>().user?.id == sellerId;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rating = seller.rating;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: sellerBrandColors,
          stops: sellerBrandStops,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SellerAvatar(imageUrl: seller.image ?? ''),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  seller.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
                    height: 1.2,
                  ),
                ),
                if (rating != null) ...[
                  const SizedBox(height: 6),
                  SellerRatingRow(
                    rating: rating,
                    reviewsCount: seller.reviewsCount,
                  ),
                ],
              ],
            ),
          ),
          if (!_isOwnProfile(context)) ...[
            const SizedBox(width: 6),
            SellerContactButton(sellerId: sellerId),
          ],
        ],
      ),
    );
  }
}
