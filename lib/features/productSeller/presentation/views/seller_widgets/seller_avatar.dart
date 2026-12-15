import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Round seller photo with a gold ring and a verified badge.
class SellerAvatar extends StatelessWidget {
  const SellerAvatar({super.key, required this.imageUrl, this.size = 76});

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipOval(
            child: CustomNetWorkImage(
              imageUrl: imageUrl,
              raduis: 50,
              fit: BoxFit.cover,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.yellowColor, width: 2.4),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.yellowColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                size: 11,
                color: Color(0xff1A1205),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
