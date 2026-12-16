import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/compare_model.dart';
import 'compare_card.dart';
import 'compare_spec_rows.dart';
import 'desc_card.dart';
import 'empty_slot.dart';
import 'product_header.dart';
import 'spec_card.dart';
import 'vs_badge.dart';

/// The side-by-side comparison: product cards on top, then the spec rows
/// that carry a value, then the descriptions.
class ComparisonTable extends StatelessWidget {
  const ComparisonTable({super.key, required this.products});

  /// One or two products. With one, an empty slot beside it lets the user
  /// go back and pick another.
  final List<CompareProduct> products;

  @override
  Widget build(BuildContext context) {
    final rows = buildSpecRows(context, products);
    final hasDescription = products.any((p) => p.description != null);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            Expanded(child: ProductHeader(product: products.first)),
            const VsBadge(),
            Expanded(
              child: products.length > 1
                  ? ProductHeader(product: products[1])
                  : const EmptySlot(),
            ),
          ],
        ),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 16),
          SpecCard(rows: rows),
        ],
        if (hasDescription) ...[
          const SizedBox(height: 16),
          DescCard(products: products),
        ],
        if (rows.isEmpty && !hasDescription) ...[
          const SizedBox(height: 16),
          CompareCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Text(
              context.tr(LocaleKeys.noCompareValues),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
