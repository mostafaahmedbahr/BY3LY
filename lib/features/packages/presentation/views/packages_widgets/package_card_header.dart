import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../data/models/packages_model.dart';
import 'packages_formatters.dart';

/// Package name with its duration chip, and the description under them.
class PackageCardHeader extends StatelessWidget {
  const PackageCardHeader({super.key, required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    final durationLabel = package.durationLabel;
    final description = package.description?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                package.name ?? '',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: context.colors.text,
                ),
              ),
            ),
            if (durationLabel.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mainColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  durationLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.mainColor,
                  ),
                ),
              ),
          ],
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            package.description!,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.6,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
