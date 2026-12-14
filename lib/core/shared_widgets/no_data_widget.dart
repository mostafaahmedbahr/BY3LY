import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../utils/app_colors/app_colors.dart';

/// Empty state: illustration with a short caption.
class NoDataWidget extends StatelessWidget {
  const NoDataWidget({super.key, required this.image, required this.text});

  final String image;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(image, height: 175, width: 235, fit: BoxFit.cover),
          const SizedBox(height: 20),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }
}
