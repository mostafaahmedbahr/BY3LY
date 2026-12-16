import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// The package features, one check-marked line each.
class PackageFeaturesList extends StatelessWidget {
  const PackageFeaturesList({super.key, required this.features});

  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final feature in features)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.mainColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    feature,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: context.colors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
