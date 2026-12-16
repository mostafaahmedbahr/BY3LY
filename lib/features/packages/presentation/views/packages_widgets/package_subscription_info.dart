import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/packages_model.dart';
import 'packages_formatters.dart';

/// The user's subscription to this package: expiry date and ads left.
class PackageSubscriptionInfo extends StatelessWidget {
  const PackageSubscriptionInfo({super.key, required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    final remainingAds = package.remainingAds;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mainColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.calendar_month_outlined,
            label: context.tr(LocaleKeys.expiryDate),
            value: formatDay(package.endsAt),
          ),
          const SizedBox(height: 6),
          _InfoRow(
            icon: Icons.campaign_outlined,
            label: context.tr(LocaleKeys.remainingAds),
            value: remainingAds != null
                ? '$remainingAds ${context.tr(LocaleKeys.adsCount)}'
                : '...',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.colors.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: context.colors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: context.colors.text,
          ),
        ),
      ],
    );
  }
}
