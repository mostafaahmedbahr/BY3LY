import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/compare_model.dart';
import 'compare_card.dart';

/// The products' descriptions, side by side.
class DescCard extends StatelessWidget {
  const DescCard({super.key, required this.products});

  final List<CompareProduct> products;

  @override
  Widget build(BuildContext context) {
    return CompareCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(LocaleKeys.descriptionLabel),
            style: TextStyle(
              fontSize: 11,
              color: context.colors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          CompareValuesRow(
            values: [for (final p in products) p.description ?? '-'],
            dividerSpacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            builder: (text) => Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: context.colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
