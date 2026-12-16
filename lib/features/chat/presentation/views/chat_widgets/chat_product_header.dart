import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:by3ly/core/shared_widgets/custom_cached_network_image.dart';
import 'package:by3ly/core/extensions/navigate.dart';
import 'package:by3ly/core/routing/routes.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../data/models/chat_models.dart';

class ChatProductHeader extends StatelessWidget {
  const ChatProductHeader({super.key, required this.product});

  final ChatProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: product.id == null
          ? null
          : () => context.pushNamed(
              Routes.productDetailsView,
              arguments: {'productId': product.id, 'type': 'home'},
            ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 48,
                width: 48,
                child: CustomNetWorkImage(
                  imageUrl: product.image ?? '',
                  raduis: 10,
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
                      fontWeight: FontWeight.w600,
                      color: context.colors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.priceLabel.isEmpty
                        ? ''
                        : '${product.priceLabel} ${context.tr(LocaleKeys.currencyEgp)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: context.colors.accent,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: context.colors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
