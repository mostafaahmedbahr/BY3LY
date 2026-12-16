import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/packages_model.dart';
import 'packages_formatters.dart';

/// Price (or "free") with its currency, and the ads-limit chip.
class PackagePriceRow extends StatelessWidget {
  const PackagePriceRow({super.key, required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    final isFree = package.isFree == true;
    final currency = package.currency?.trim() ?? '';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          isFree ? context.tr(LocaleKeys.free) : formatAmount(package.price),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.mainColor,
          ),
        ),
        if (!isFree && currency.isNotEmpty) ...[
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              package.currency!,
              style: TextStyle(
                fontSize: 12,
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (package.adsLimit != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.colors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${package.adsLimit} ${context.tr(LocaleKeys.adsCount)}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.mainColor,
              ),
            ),
          ),
      ],
    );
  }
}
