import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../data/models/wallet_history_model.dart';
import 'wallet_history_item_card.dart';

/// The wallet movements as a column of cards (inside the page's list), or
/// an empty message.
class WalletHistoryList extends StatelessWidget {
  const WalletHistoryList({super.key, required this.items});

  final List<WalletHistoryItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            context.tr(LocaleKeys.noPreviousTransactions),
            style: TextStyle(
              fontSize: 13.5,
              color: context.colors.textSecondary,
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          WalletHistoryItemCard(item: items[i]),
        ],
      ],
    );
  }
}
