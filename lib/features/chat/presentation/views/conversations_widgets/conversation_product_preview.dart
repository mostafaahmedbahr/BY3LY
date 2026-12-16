import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../data/models/chat_models.dart';

/// Compact product preview shown inside a conversation item.
class ConversationProductPreview extends StatelessWidget {
  const ConversationProductPreview({super.key, required this.product});

  final ChatProductModel product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              height: 40,
              width: 40,
              child: CustomNetWorkImage(
                imageUrl: product.image ?? '',
                raduis: 9,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 3),
                if (product.priceLabel.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${product.priceLabel} ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: context.colors.accent,
                        ),
                      ),
                      Text(
                        LocaleKeys.currencyEgp.tr(),
                        style: TextStyle(
                          fontSize: 10,
                          color: context.colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
