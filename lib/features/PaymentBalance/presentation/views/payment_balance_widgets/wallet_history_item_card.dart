import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

import '../../../../packages/presentation/views/packages_widgets/packages_formatters.dart';
import '../../../data/models/wallet_history_model.dart';
import 'receipt_sheet.dart';
import 'wallet_formatters.dart';
import 'wallet_status_pill.dart';
import 'wallet_transaction_badge.dart';
import 'wallet_view_receipt_button.dart';

/// One wallet movement: direction badge, title and signed amount, date and
/// status, payment method and, for transfers, a "View receipt" button.
class WalletHistoryItemCard extends StatelessWidget {
  const WalletHistoryItemCard({super.key, required this.item});

  final WalletHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final accent = item.accentColor;
    final method = paymentMethodName(context, item.paymentMethod);
    final secondary = context.colors.textSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          WalletTransactionBadge(color: accent, pointsUp: item.pointsUp),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: context.colors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${item.isCredit ? '+' : '-'} ${formatAmount(item.amount)}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (item.dateLabel.isNotEmpty) ...[
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 13,
                        color: secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.dateLabel,
                        style: TextStyle(fontSize: 11.5, color: secondary),
                      ),
                    ],
                    const Spacer(),
                    WalletStatusPill(item: item),
                  ],
                ),
                if (method.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.payments_outlined,
                        size: 12,
                        color: secondary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        method,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: secondary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ],
                if (item.hasReceipt) ...[
                  const SizedBox(height: 8),
                  Divider(height: 1, color: context.colors.border),
                  const SizedBox(height: 8),
                  WalletViewReceiptButton(
                    onTap: () => showReceiptSheet(context, item.receiptUrl!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
