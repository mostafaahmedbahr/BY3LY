import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';

/// Big bold green price with the currency subdued next to it.
class ProductPriceRow extends StatelessWidget {
  const ProductPriceRow({super.key, required this.price, this.currency = ''});

  final String price;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          price,
          style: const TextStyle(
            fontSize: 26,
            height: 1.0,
            fontWeight: FontWeight.w900,
            color: AppColors.mainColor,
            letterSpacing: -0.3,
          ),
        ),
        if (currency.isNotEmpty) ...[
          const CustomSizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              currency,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
