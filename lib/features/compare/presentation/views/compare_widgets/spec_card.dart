import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

import 'compare_card.dart';
import 'spec_row_data.dart';

/// The spec table: each row shows its label above the products' values.
/// The price row is highlighted in the brand color.
class SpecCard extends StatelessWidget {
  const SpecCard({super.key, required this.rows});

  final List<SpecRowData> rows;

  @override
  Widget build(BuildContext context) {
    return CompareCard(
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.colors.border),
            _SpecRow(row: rows[i]),
          ],
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.row});

  final SpecRowData row;

  @override
  Widget build(BuildContext context) {
    final style = _valueStyle(context, row);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        children: [
          Text(
            row.label,
            style: TextStyle(
              fontSize: 11,
              color: context.colors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          CompareValuesRow(
            values: row.values,
            dividerHeight: 20,
            builder: (value) =>
                Text(value, textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }

  static TextStyle _valueStyle(BuildContext context, SpecRowData row) {
    final decoration = row.strikethrough
        ? TextDecoration.lineThrough
        : TextDecoration.none;
    if (row.highlight) {
      return TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.mainColor,
        decoration: decoration,
      );
    }
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: context.colors.text,
      decoration: decoration,
    );
  }
}
