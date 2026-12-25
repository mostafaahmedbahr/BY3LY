import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/sale_price.dart';
import 'package:flutter/material.dart';

/// A product's price. When it is discounted, [salePrice] takes its place;
/// above it are the original price, struck through, and what the discount
/// takes off: "-200 (10%)".
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.salePrice,
    required this.style,
  });

  final String? price;

  /// The price after the discount; null when there is none.
  final String? salePrice;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final current = Text(
      salePrice ?? price ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (salePrice == null) return current;

    final discount = discountLabelOf(price, salePrice);
    // Follows the main price: 11 on cards, 13 on the details page.
    final small = TextStyle(
      fontSize: ((style.fontSize ?? 15) / 2).clamp(11, 14).toDouble(),
      height: 1.2,
      color: context.colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Shrinks instead of cutting a long price off in a narrow card.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                price ?? '',
                style: small.copyWith(decoration: TextDecoration.lineThrough),
              ),
              if (discount != null) ...[
                const SizedBox(width: 5),
                Text(
                  '-$discount',
                  // Keeps the minus and the brackets in place in Arabic.
                  textDirection: TextDirection.ltr,
                  style: small.copyWith(
                    color: AppColors.redColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
        current,
      ],
    );
  }
}
