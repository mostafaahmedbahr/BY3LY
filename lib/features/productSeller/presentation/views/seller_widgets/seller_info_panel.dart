import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/features/productSeller/data/models/product_seller_model.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'seller_info_row.dart';

/// The seller's name, phone and, when set, store name: the profile tab.
class SellerInfoPanel extends StatelessWidget {
  const SellerInfoPanel({super.key, required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final storeName = seller.displayStoreName;
    final divider = Divider(height: 20, color: context.colors.border);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        children: [
          SellerInfoRow(
            icon: Icons.person_rounded,
            label: context.tr(LocaleKeys.sellerNameLabel),
            value: seller.name ?? '-',
          ),
          divider,
          SellerInfoRow(
            icon: Icons.phone_rounded,
            label: context.tr(LocaleKeys.sellerPhone),
            value: seller.phone ?? '-',
          ),
          if (storeName != null) ...[
            divider,
            SellerInfoRow(
              icon: Icons.storefront_rounded,
              label: context.tr(LocaleKeys.viewStore),
              value: storeName,
            ),
          ],
        ],
      ),
    );
  }
}
