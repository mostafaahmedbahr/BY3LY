import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../../data/models/packages_model.dart';
import 'package_card_header.dart';
import 'package_features_list.dart';
import 'package_price_row.dart';
import 'package_subscribe_button.dart';
import 'package_subscription_info.dart';

/// One subscription package: header, price, features, the user's current
/// subscription to it, and the subscribe / renew button.
class PackageCard extends StatelessWidget {
  const PackageCard({super.key, required this.package});

  final Package package;

  @override
  Widget build(BuildContext context) {
    final features = package.features ?? const <String>[];
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PackageCardHeader(package: package),
            const SizedBox(height: 10),
            PackagePriceRow(package: package),
            if (features.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: context.colors.border),
              const SizedBox(height: 12),
              PackageFeaturesList(features: features),
            ],
            if (package.isSubscribed == true) ...[
              const SizedBox(height: 12),
              PackageSubscriptionInfo(package: package),
            ],
            const SizedBox(height: 8),
            PackageSubscribeButton(package: package),
          ],
        ),
      ),
    );
  }
}
